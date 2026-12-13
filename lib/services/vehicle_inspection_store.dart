import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/vehicle_inspection.dart';
import 'local_data_cipher.dart';
import 'secure_photo_store.dart';

/// Guarda las actas de entrega y devolución en este dispositivo.
///
/// La lista se cifra con la llave del Android Keystore (canal
/// `renta/secure_storage`) y cada foto se guarda cifrada aparte con
/// [SecurePhotoStore]. Hay un archivo por cuenta, así una sesión no ve las
/// actas de otra.
class VehicleInspectionStore {
  VehicleInspectionStore({
    required String ownerId,
    LocalDataCipher? cipher,
    SecurePhotoStore? photos,
    Future<Directory> Function()? directory,
  }) : _ownerKey = _safeName(ownerId),
       _cipher = cipher ?? createLocalDataCipher(),
       photos = photos ?? SecurePhotoStore(),
       _directory = directory ?? getApplicationSupportDirectory;

  final String _ownerKey;
  final LocalDataCipher _cipher;
  final SecurePhotoStore photos;
  final Future<Directory> Function() _directory;

  static bool get supported => !kIsWeb;

  static String _safeName(String value) {
    final clean = value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return clean.isEmpty ? 'guest' : clean;
  }

  Future<File> _file() async {
    final base = await _directory();
    final folder = Directory('${base.path}/vehicle_inspections');
    await folder.create(recursive: true);
    return File('${folder.path}/$_ownerKey.enc');
  }

  Future<List<VehicleInspection>> _readAll() async {
    final file = await _file();
    if (!await file.exists()) return [];
    final content = await file.readAsString();
    if (content.trim().isEmpty) return [];
    final decoded = jsonDecode(await _cipher.decrypt(content)) as List<dynamic>;
    return [
      for (final item in decoded)
        VehicleInspection.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<void> _writeAll(List<VehicleInspection> items) async {
    final file = await _file();
    final encrypted = await _cipher.encrypt(
      jsonEncode([for (final item in items) item.toJson()]),
    );
    // Escribe en un temporal y lo renombra: no deja el archivo a medias.
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(encrypted, flush: true);
    await temp.rename(file.path);
  }

  /// Actas de una reserva, la más reciente primero.
  Future<List<VehicleInspection>> forReservation(String reservationId) async {
    final all = await _readAll();
    return all.where((item) => item.reservationId == reservationId).toList()
      ..sort((a, b) => b.takenAt.compareTo(a.takenAt));
  }

  /// Guarda la foto y el acta. Si falla la escritura, borra la foto para no
  /// dejar evidencia huérfana.
  Future<VehicleInspection> add({
    required String reservationId,
    required InspectionKind kind,
    required Uint8List photo,
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    required DateTime takenAt,
    required bool verifiedByDevice,
  }) async {
    final all = await _readAll();
    if (kind == InspectionKind.dropoff &&
        !all.any(
          (item) =>
              item.reservationId == reservationId &&
              item.kind == InspectionKind.pickup,
        )) {
      throw StateError('Primero registra la entrega del vehículo.');
    }
    final photoName = await photos.save(photo);
    final record = VehicleInspection(
      id: '${takenAt.microsecondsSinceEpoch}',
      reservationId: reservationId,
      kind: kind,
      photoName: photoName,
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracyMeters,
      takenAt: takenAt.toUtc(),
      verifiedByDevice: verifiedByDevice,
    );
    try {
      await _writeAll([record, ...all]);
    } catch (_) {
      await photos.delete(photoName);
      rethrow;
    }
    return record;
  }
}

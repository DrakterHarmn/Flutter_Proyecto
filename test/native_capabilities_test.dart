import 'dart:io';
import 'dart:typed_data';

import 'package:alquiler_vehiculos/models/reservation_approval.dart';
import 'package:alquiler_vehiculos/models/solicitud_reserva.dart';
import 'package:alquiler_vehiculos/models/vehicle_inspection.dart';
import 'package:alquiler_vehiculos/screens/vehicle_inspection_screen.dart';
import 'package:alquiler_vehiculos/services/device_auth.dart';
import 'package:alquiler_vehiculos/services/secure_photo_store.dart';
import 'package:alquiler_vehiculos/services/vehicle_inspection_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;

import 'drift_repository_test.dart' show TestCipher;

/// Fotos en memoria en lugar del canal cifrado de Android.
class MemoryPhotoStore extends SecurePhotoStore {
  final saved = <String, Uint8List>{};
  @override
  Future<String> save(Uint8List bytes) async {
    final name = 'foto-${saved.length}.bin';
    saved[name] = bytes;
    return name;
  }

  @override
  Future<Uint8List?> read(String? name) async => saved[name];
  @override
  Future<void> delete(String? name) async => saved.remove(name);
}

/// Actas en memoria: evita E/S real dentro de testWidgets.
class MemoryInspectionStore extends VehicleInspectionStore {
  MemoryInspectionStore() : super(ownerId: 'test', photos: MemoryPhotoStore());
  final items = <VehicleInspection>[];
  @override
  Future<List<VehicleInspection>> forReservation(String reservationId) async =>
      items.where((i) => i.reservationId == reservationId).toList();
  @override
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
    final record = VehicleInspection(
      id: '${items.length}',
      reservationId: reservationId,
      kind: kind,
      photoName: await photos.save(photo),
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracyMeters,
      takenAt: takenAt,
      verifiedByDevice: verifiedByDevice,
    );
    items.insert(0, record);
    return record;
  }
}

class FakeDeviceAuth implements DeviceAuth {
  FakeDeviceAuth(this.status);
  DeviceAuthStatus status;
  int calls = 0;
  @override
  Future<DeviceAuthResult> verify(String reason) async {
    calls++;
    return DeviceAuthResult(status, 'resultado de prueba');
  }
}

final reservation = SolicitudReserva(
  id: 'res-1',
  vehiculoId: 'auto',
  vehiculoNombre: 'Toyota Yaris',
  tipo: 'car',
  inicio: DateTime.utc(2026, 12, 20),
  fin: DateTime.utc(2026, 12, 22),
  dias: 2,
  tarifaDiaria: 100,
  total: 200,
  lugarId: 'empresa',
  empresaNombre: 'Renta Cusco',
  empresaDireccion: 'Av. Sol 100',
  estado: 'request_pending',
  facturaId: 'FAC-1',
  pais: 'Perú',
  cliente: 'Cliente',
);

Position fakePosition() => Position(
  latitude: -13.5319,
  longitude: -71.9675,
  timestamp: DateTime.utc(2026, 12, 20, 9),
  accuracy: 8,
  altitude: 3400,
  altitudeAccuracy: 5,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  group('Constancia de aceptación con huella', () {
    test('guarda y recupera la marca de verificación del dispositivo', () {
      final approval = ReservationApproval(
        acceptedAt: DateTime.utc(2026, 12, 10),
        totalCents: 20000,
        verifiedByDevice: true,
      );
      final copy = ReservationApproval.fromJson(approval.toJson());
      expect(copy.verifiedByDevice, isTrue);
    });

    test('las constancias anteriores siguen leyéndose sin la marca', () {
      final old = ReservationApproval.fromJson({
        'acceptedAt': '2026-10-29T20:00:00.000Z',
        'totalCents': 34000,
        'termsVersion': ReservationApproval.currentTermsVersion,
      });
      expect(old.verifiedByDevice, isFalse);
      expect(old.toJson().containsKey('verifiedByDevice'), isFalse);
    });
  });

  group('Almacén cifrado de actas', () {
    late Directory dir;
    late MemoryPhotoStore photos;
    VehicleInspectionStore store(String owner) => VehicleInspectionStore(
      ownerId: owner,
      cipher: TestCipher(),
      photos: photos,
      directory: () async => dir,
    );

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('actas_test');
      photos = MemoryPhotoStore();
    });
    tearDown(() => dir.delete(recursive: true));

    Future<VehicleInspection> add(
      VehicleInspectionStore s,
      InspectionKind kind,
    ) => s.add(
      reservationId: 'res-1',
      kind: kind,
      photo: Uint8List.fromList([1, 2, 3]),
      latitude: -13.53,
      longitude: -71.96,
      accuracyMeters: 10,
      takenAt: DateTime.utc(2026, 12, 20, 9),
      verifiedByDevice: true,
    );

    test('no permite registrar la devolución antes que la entrega', () async {
      await expectLater(
        add(store('a'), InspectionKind.dropoff),
        throwsStateError,
      );
      expect(photos.saved, isEmpty);
    });

    test('guarda cifrado, persiste y separa por cuenta', () async {
      await add(store('a'), InspectionKind.pickup);
      await add(store('a'), InspectionKind.dropoff);

      final again = await store('a').forReservation('res-1');
      expect(again.map((i) => i.kind), contains(InspectionKind.dropoff));
      expect(again, hasLength(2));
      expect(await store('b').forReservation('res-1'), isEmpty);

      final file = File('${dir.path}/vehicle_inspections/a.enc');
      final raw = await file.readAsString();
      expect(raw, startsWith('enc:v1:'));
      expect(raw, isNot(contains('res-1')));
    });
  });

  group('Acta de entrega: huella → foto → ubicación → registro', () {
    late MemoryInspectionStore store;
    late FakeDeviceAuth auth;
    late int photosTaken, positionsRead;

    setUp(() {
      store = MemoryInspectionStore();
      auth = FakeDeviceAuth(DeviceAuthStatus.verified);
      DeviceAuth.instance = auth;
      photosTaken = 0;
      positionsRead = 0;
    });

    Widget screen({bool cancelPhoto = false}) => MaterialApp(
      home: VehicleInspectionScreen(
        reservation: reservation,
        store: store,
        capturePhoto: () async {
          photosTaken++;
          return cancelPhoto
              ? null
              : Uint8List.fromList(
                  img.encodePng(img.Image(width: 4, height: 4)),
                );
        },
        readPosition: () async {
          positionsRead++;
          return fakePosition();
        },
      ),
    );

    testWidgets('con huella, foto y ubicación agrega el acta', (tester) async {
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar entrega'));
      await tester.pumpAndSettle();

      expect(auth.calls, 1);
      expect(store.items, hasLength(1));
      expect(store.items.single.kind, InspectionKind.pickup);
      expect(store.items.single.latitude, -13.5319);
      expect(find.text('Confirmada con huella o PIN'), findsOneWidget);
    });

    testWidgets('si la huella se cancela no toma foto ni guarda', (
      tester,
    ) async {
      auth.status = DeviceAuthStatus.cancelled;
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar entrega'));
      await tester.pumpAndSettle();

      expect(photosTaken, 0);
      expect(store.items, isEmpty);
    });

    testWidgets('si se cancela la foto no pide ubicación ni guarda', (
      tester,
    ) async {
      await tester.pumpWidget(screen(cancelPhoto: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrar entrega'));
      await tester.pumpAndSettle();

      expect(photosTaken, 1);
      expect(positionsRead, 0);
      expect(store.items, isEmpty);
    });

    testWidgets('la devolución empieza deshabilitada', (tester) async {
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      final button = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Registrar devolución'),
          matching: find.byWidgetPredicate((w) => w is OutlinedButton),
        ),
      );
      expect(button.onPressed, isNull);
    });
  });
}

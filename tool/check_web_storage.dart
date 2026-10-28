// Browser-only end-to-end diagnostic. Uses a separate database with test data.
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/models/driver_license.dart';
import 'package:alquiler_vehiculos/models/support_record.dart';
import 'package:alquiler_vehiculos/models/rental_company.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/services/local_data_cipher.dart';
import 'package:alquiler_vehiculos/services/secure_photo_store.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';

@JS('document.body.setAttribute')
external void setResult(JSString key, JSString value);

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase(
    driftDatabase(
      name: 'alquiler_browser_diagnostic_v2',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.dart.js'),
        onResult: requirePersistentWebStorage,
      ),
    ),
  );
  final repository = DriftRentalRepository(database: db, ownerId: 'diagnostic');
  final photos = SecurePhotoStore();
  String message;
  try {
    await repository.initialize(AppController.catalogoDemo);
    final cipher = createLocalDataCipher();
    final encrypted = await cipher.encrypt('Prueba privada: Perú');
    check(encrypted.startsWith('enc:v1:web:'), 'Formato de cifrado');
    check(!encrypted.contains('Perú'), 'Texto privado expuesto');
    check(
      await cipher.decrypt(encrypted) == 'Prueba privada: Perú',
      'Cifrado/descifrado',
    );
    final parts = encrypted.split(':');
    parts[4] = '${parts[4][0] == 'A' ? 'B' : 'A'}${parts[4].substring(1)}';
    var tamperRejected = false;
    try {
      await cipher.decrypt(parts.join(':'));
    } catch (_) {
      tamperRejected = true;
    }
    check(tamperRejected, 'Debe rechazar contenido alterado');
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    final saved = await repository.profile();
    final phase = saved == null ? 'written' : 'persisted';
    if (saved == null) {
      final photo = await photos.save(bytes);
      await repository.saveProfile(
        RentalProfile(name: 'Prueba Perú', country: 'Perú'),
      );
      final today = DateTime.now();
      await repository.saveDriverLicense(
        DriverLicense(
          number: 'TEST-1234',
          category: 'A-I',
          issuer: 'MTC prueba',
          issuedAt: DateTime(today.year - 1),
          expiresAt: DateTime(today.year + 5),
        ),
      );
      await repository.saveSupportRecord(
        SupportRecord(
          id: 'test-support',
          kind: 'ticket',
          title: 'Prueba',
          description: 'Prueba de soporte',
          occurredAt: today,
          location: 'Lima',
          photoNames: [photo],
        ),
      );
      await repository.setFavorite('car-corolla', true);
      await repository.setPreferredPayment(PaymentMethod.yape);
      await repository.savePricing(
        const RentalPricing(insuranceCents: 350, serviceFeeCents: 225),
      );
      final now = DateTime.now();
      await repository.createReservation(
        vehicle: AppController.catalogoDemo.first,
        start: DateTime(now.year, now.month, now.day + 1),
        end: DateTime(now.year, now.month, now.day + 3),
        company: const RentalCompany(
          id: 'node/test',
          name: 'Empresa de prueba',
          address: 'Lima',
          latitude: -12.1,
          longitude: -77,
          distanceMeters: 0,
          primaryType: 'car_rental',
        ),
        customerName: 'Prueba Perú',
        country: 'Perú',
        paymentMethod: PaymentMethod.cash,
      );
    }
    final profile = (await repository.profile())!;
    check(
      profile.name == 'Prueba Perú' &&
          (await repository.driverLicenses()).single.number == 'TEST-1234',
      'Perfil/licencia',
    );
    final restored = await photos.read(
      (await repository.supportRecords()).single.photoNames.single,
    );
    check(
      restored != null && restored.join(',') == bytes.join(','),
      'Foto cifrada persistente',
    );
    check((await repository.favorites()).contains('car-corolla'), 'Favoritos');
    check(
      await repository.preferredPayment() == PaymentMethod.yape,
      'Preferencia de pago',
    );
    final reservation = (await repository.reservations()).single;
    check(
      reservation.total == 285.75 &&
          reservation.paymentMethod == PaymentMethod.cash &&
          reservation.driverLicense?.number == 'TEST-1234',
      'Reserva y céntimos',
    );
    final temporary = await photos.save(bytes);
    await photos.delete(temporary);
    check(await photos.read(temporary) == null, 'Borrado de foto');
    setResult('data-test-result'.toJS, 'passed-$phase'.toJS);
    message =
        'Comprobación correcta: $phase. Recarga para verificar persistencia.';
  } catch (error) {
    setResult('data-test-result'.toJS, 'failed: $error'.toJS);
    message = 'Falló la comprobación: $error';
  } finally {
    await repository.close();
  }
  runApp(
    MaterialApp(
      home: Scaffold(body: Center(child: Text(message))),
    ),
  );
}

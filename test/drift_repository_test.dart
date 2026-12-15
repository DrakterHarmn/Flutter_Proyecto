import 'dart:convert';
import 'dart:io';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/database/legacy_reader_native.dart';
import 'package:alquiler_vehiculos/database/legacy_snapshot.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/models/driver_license.dart';
import 'package:alquiler_vehiculos/models/rental_company.dart';
import 'package:alquiler_vehiculos/models/solicitud_reserva.dart';
import 'package:alquiler_vehiculos/models/support_record.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/local_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/services/local_data_cipher.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Test double only. Production uses authenticated AES-GCM, never base64 as encryption.
class TestCipher implements LocalDataCipher {
  @override
  Future<String> encrypt(String value) async =>
      'enc:v1:${base64Encode(utf8.encode(value))}';
  @override
  Future<String> decrypt(String value) async => value.startsWith('enc:v1:')
      ? utf8.decode(base64Decode(value.substring(7)))
      : value;
}

const company = RentalCompany(
  id: 'node/123',
  name: 'Empresa original',
  address: 'Lima',
  latitude: -12.1,
  longitude: -77,
  distanceMeters: 0,
  primaryType: 'car_rental',
);
DateTime day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'la caché de Drift responde búsquedas de empresas repetidas y sin conexión',
    () async {
      var offline = false;
      var calls = 0;
      final repository = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
        companySearch: OsmCompanySearch(
          client: MockClient((_) async {
            calls++;
            if (offline) throw http.ClientException('offline');
            return http.Response(
              jsonEncode({
                'elements': [
                  {
                    'type': 'node',
                    'id': 123,
                    'lat': -12.1,
                    'lon': -77.0,
                    'tags': {
                      'name': 'Empresa original',
                      'amenity': 'car_rental',
                    },
                  },
                ],
              }),
              200,
            );
          }),
        ),
      );
      try {
        await repository.initialize(AppController.catalogoDemo);
        final first = await repository.searchCompanies(
          latitude: -12.1,
          longitude: -77,
          kind: 'car',
          radiusMeters: 3000,
        );
        expect(first.fromCache, false);
        expect(first.companies.single.id, 'node/123');
        await repository.searchCompanies(
          latitude: -12.1,
          longitude: -77,
          kind: 'car',
          radiusMeters: 3000,
        );
        expect(calls, 1);
        await repository.database.customStatement(
          'UPDATE company_searches SET fetched_at = 0',
        );
        offline = true;
        final cached = await repository.searchCompanies(
          latitude: -12.1,
          longitude: -77,
          kind: 'car',
          radiusMeters: 3000,
        );
        expect(cached.fromCache, true);
        expect(cached.companies.single.id, 'node/123');
        expect(cached.notice, contains('guardados'));
      } finally {
        await repository.close();
      }
    },
  );

  test(
    'un fallo al iniciar bloquea el catálogo y reintenta sin inventar datos',
    () async {
      var fail = true;
      final repository = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async {
          if (fail) throw StateError('No se pudo leer el origen.');
          return null;
        },
      );
      final controller = AppController(repository: repository);
      try {
        await controller.inicializar();
        expect(controller.vehiculos, isEmpty);
        expect(controller.error, contains('No se pudo leer el origen'));
        fail = false;
        await controller.inicializar();
        expect(
          controller.vehiculos,
          hasLength(AppController.catalogoDemo.length),
        );
        expect(controller.error, isNull);
      } finally {
        controller.dispose();
        await repository.close();
      }
    },
  );

  test('un archivo sqflite real importa todo el historial personal una sola vez, sin modificar el original', () async {
    final directory = await Directory.systemTemp.createTemp('renta-migrate-');
    final oldPath = '${directory.path}/old.db';
    final newFile = File('${directory.path}/new.sqlite');
    final cipher = TestCipher();
    final old = LocalRentalRepository(databasePath: oldPath, cipher: cipher);
    await old.initialize(AppController.catalogoDemo);
    await old.setFavorite('car-corolla', true);
    await old.setTheme('dark');
    await old.savePricing(
      const RentalPricing(insuranceCents: 350, serviceFeeCents: 225),
    );
    await old.saveProfile(
      RentalProfile(
        name: 'Ana Torres',
        country: 'Perú',
        documentNumber: '12345678',
        phone: '987654321',
        email: 'ana@example.test',
        address: 'Lima',
        licenseNumber: 'Q12345678',
        licenseCategory: 'A-I',
        licenseRestrictions: 'Lentes',
        licenseIssuedAt: DateTime(2020),
        licenseExpiresAt: DateTime(2030),
        licenseFrontPath: 'front.enc',
        licenseBackPath: 'back.enc',
      ),
    );
    final booking = await old.createReservation(
      vehicle: AppController.catalogoDemo.first,
      start: day(1),
      end: day(3),
      company: company,
      customerName: 'Ana Torres',
      country: 'Perú',
    );
    await old.saveSupportRecord(
      SupportRecord(
        id: 'ticket-original',
        kind: 'ticket',
        title: 'Consulta',
        description: 'Consulta original',
        occurredAt: day(0),
        location: 'Lima',
        photoNames: ['support.enc'],
      ),
    );
    await old.close();
    final sourceBytes = await File(oldPath).readAsBytes();
    var loads = 0;
    var repository = DriftRentalRepository(
      database: AppDatabase(NativeDatabase(newFile)),
      cipher: cipher,
      legacyLoader: () {
        loads++;
        return readLegacyDatabaseAt(oldPath);
      },
    );
    try {
      await repository.initialize(AppController.catalogoDemo);
      final restored = (await repository.reservations()).single;
      expect(restored.id, booking.id);
      expect(restored.facturaId, booking.facturaId);
      expect(restored.inicio, booking.inicio);
      expect(restored.total, 285.75);
      expect(restored.empresaNombre, 'Empresa original');
      expect(restored.paymentMethod, isNull);
      expect(await repository.favorites(), {'car-corolla'});
      expect(await repository.theme(), 'dark');
      final profile = (await repository.profile())!;
      expect(profile.documentNumber, '12345678');
      expect(profile.licenseNumber, 'Q12345678');
      expect(profile.licenseRestrictions, 'Lentes');
      expect(profile.licenseFrontPath, 'front.enc');
      expect(profile.licenseBackPath, 'back.enc');
      expect((await repository.supportRecords()).single.photoNames, [
        'support.enc',
      ]);
      final privateRow = await repository.database
          .select(repository.database.profiles)
          .getSingle();
      expect(privateRow.privateData, startsWith('enc:v1:'));
      expect(privateRow.privateData, isNot(contains('Ana Torres')));
      final license = await repository.database
          .select(repository.database.driverLicenses)
          .getSingle();
      expect(license.privateData, startsWith('enc:v1:'));
      await repository.cancelReservation(booking.id);
      await repository.setFavorite('car-corolla', false);
      await repository.setPreferredPayment(PaymentMethod.plin);
      await repository.close();
      repository = DriftRentalRepository(
        database: AppDatabase(NativeDatabase(newFile)),
        cipher: cipher,
        legacyLoader: () async {
          loads++;
          throw StateError('No debe volver a importar.');
        },
      );
      await repository.initialize(AppController.catalogoDemo);
      expect(loads, 1);
      expect((await repository.reservations()).single.estado, 'cancelled');
      expect(await repository.favorites(), isEmpty);
      expect(await repository.preferredPayment(), PaymentMethod.plin);
      expect(await File(oldPath).readAsBytes(), sourceBytes);
    } finally {
      await repository.close();
      for (final entry in await directory.list().toList()) {
        await entry.delete();
      }
      await directory.delete();
    }
  });

  test('una importación fallida deshace la marca y las filas y se puede reintentar', () async {
    var invalid = true;
    final tables = <String, List<Map<String, Object?>>>{
      'vehicles': [
        {
          'id': 'car-corolla',
          'name': 'Corolla',
          'brand': 'Toyota',
          'category': 'Sedan',
          'kind': 'car',
          'daily_rate': 140.0,
          'image': 'car.jpg',
          'transmission': 'Manual',
          'seats': 5,
          'engine_cc': null,
          'fuel': 'Gasoline',
          'sort_order': 0,
        },
      ],
      'reservations': [
        {
          'id': 'original',
          'invoice_id': 'FAC-original',
          'customer_name': 'Ana',
          'country': 'Perú',
          'vehicle_id': 'car-corolla',
          'vehicle_name': 'Corolla',
          'kind': 'car',
          'start': day(1).toIso8601String(),
          'end': day(3).toIso8601String(),
          'days': 2,
          'daily_rate': 140.0,
          'insurance': 3.5,
          'service_fee': 2.25,
          'estimate': 285.75,
          'company_id': 'node/123',
          'company_name': 'Local',
          'company_address': 'Lima',
          'status': 'request_pending',
          'created_at': DateTime.now().toIso8601String(),
        },
      ],
    };
    final db = AppDatabase(NativeDatabase.memory());
    final repository = DriftRentalRepository(
      database: db,
      cipher: TestCipher(),
      legacyLoader: () async {
        return LegacySnapshot({
          ...tables,
          'reservations': [
            {
              ...tables['reservations']!.single,
              'estimate': invalid ? 1.0 : 285.75,
            },
          ],
        });
      },
    );
    try {
      await expectLater(
        repository.initialize(AppController.catalogoDemo),
        throwsStateError,
      );
      expect(await db.select(db.profiles).get(), isEmpty);
      expect(await db.select(db.vehicles).get(), isEmpty);
      expect(await db.select(db.reservations).get(), isEmpty);
      expect(await db.select(db.localMigrations).get(), isEmpty);
      invalid = false;
      tables['reservations']!.single['customer_name'] = 'enc:v1:!bad!';
      await expectLater(
        repository.initialize(AppController.catalogoDemo),
        throwsFormatException,
      );
      expect(await db.select(db.localMigrations).get(), isEmpty);
      expect(await db.select(db.vehicles).get(), isEmpty);
      tables['reservations']!.single['customer_name'] = 'Ana';
      await repository.initialize(AppController.catalogoDemo);
      expect((await repository.reservations()).single.total, 285.75);
      expect(await db.select(db.localMigrations).get(), hasLength(1));
    } finally {
      await repository.close();
    }
  });

  test('el repositorio separa preferencias, favoritos, perfil y solicitudes por dueño', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final guest = DriftRentalRepository(
      database: db,
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    final ana = DriftRentalRepository(
      database: db,
      ownerId: 'user:ana',
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    try {
      await guest.initialize(AppController.catalogoDemo);
      await ana.initialize(AppController.catalogoDemo);
      await guest.saveDriverLicense(
        DriverLicense(
          number: 'Q12345678',
          category: 'A-I',
          issuer: 'MTC',
          issuedAt: day(-365),
          expiresAt: day(3650),
        ),
      );
      await guest.setFavorite('car-corolla', true);
      await guest.saveProfile(
        const RentalProfile(name: 'Invitado', country: 'Perú'),
      );
      await guest.setPreferredPayment(PaymentMethod.yape);
      final booking = await guest.createReservation(
        vehicle: AppController.catalogoDemo.first,
        start: day(1),
        end: day(3),
        company: company,
        customerName: 'Invitado',
        country: 'Perú',
      );
      expect(await ana.favorites(), isEmpty);
      expect(await ana.profile(), isNull);
      expect(await ana.preferredPayment(), isNull);
      expect(await ana.reservations(), isEmpty);
      await expectLater(ana.cancelReservation(booking.id), throwsStateError);
      await ana.clearProfile();
      expect((await guest.profile())!.name, 'Invitado');
    } finally {
      await guest.close();
      await ana.close();
    }
  });

  test('todos los métodos de pago se guardan y los datos de precio y pago sobreviven a cambios de configuración', () async {
    final repository = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    try {
      await repository.initialize(AppController.catalogoDemo);
      await repository.savePricing(
        const RentalPricing(insuranceCents: 350, serviceFeeCents: 225),
      );
      await repository.saveDriverLicense(
        DriverLicense(
          number: 'Q12345678',
          category: 'A-I',
          issuer: 'MTC',
          issuedAt: day(-365),
          expiresAt: day(3650),
        ),
      );
      final saved = <String, PaymentMethod>{};
      for (final method in PaymentMethod.values) {
        final booking = await repository.createReservation(
          vehicle: AppController.catalogoDemo.first,
          start: day(1),
          end: day(3),
          company: company,
          customerName: 'Cliente',
          country: 'Perú',
          paymentMethod: method,
        );
        saved[booking.id] = method;
      }
      await repository.setPreferredPayment(PaymentMethod.cash);
      await repository.savePricing(const RentalPricing(insuranceCents: 999));
      await repository.database.customStatement(
        'UPDATE vehicles SET daily_rate_cents = 99000',
      );
      for (final booking in await repository.reservations()) {
        expect(booking.paymentMethod, saved[booking.id]);
        expect(booking.tarifaDiaria, 140);
        expect(booking.total, 285.75);
      }
      final controller = AppController(repository: repository);
      await controller.inicializar();
      expect(controller.metodoPagoPreferido, PaymentMethod.cash);
      expect(controller.reservas, hasLength(4));
      controller.dispose();
    } finally {
      await repository.close();
    }
  });

  test('createReservation rechaza alquileres de 0 y 91 días', () async {
    final repository = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    try {
      await repository.initialize(AppController.catalogoDemo);
      // 0 días (mismo inicio y fin) y 91 días.
      for (final (start, end) in [(day(1), day(1)), (day(1), day(92))]) {
        await expectLater(
          repository.createReservation(
            vehicle: AppController.catalogoDemo.first,
            start: start,
            end: end,
            company: company,
            customerName: 'Cliente',
            country: 'Perú',
          ),
          throwsArgumentError,
        );
      }
      expect(await repository.reservations(), isEmpty);
    } finally {
      await repository.close();
    }
  });

  test('la devolución finaliza la reserva y conserva su comprobante', () async {
    final repository = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    try {
      await repository.initialize(AppController.catalogoDemo);
      await repository.saveDriverLicense(
        DriverLicense(
          number: 'Q12345678',
          category: 'A-I',
          issuer: 'MTC',
          issuedAt: day(-365),
          expiresAt: day(3650),
        ),
      );
      Future<SolicitudReserva> book() => repository.createReservation(
        vehicle: AppController.catalogoDemo.first,
        start: day(1),
        end: day(3),
        company: company,
        customerName: 'Cliente',
        country: 'Perú',
      );
      final booking = await book();
      final done = await repository.completeReservation(booking.id);
      expect(done.estado, 'completed');
      expect(done.facturaId, booking.facturaId);
      // Repetir no falla (idempotente) y la reserva no se borra.
      await repository.completeReservation(booking.id);
      expect((await repository.reservations()).single.estado, 'completed');
      // Ya no está pendiente: no se puede cancelar.
      await expectLater(
        repository.cancelReservation(booking.id),
        throwsStateError,
      );
      // Una cancelada no se puede finalizar.
      final other = await book();
      await repository.cancelReservation(other.id);
      await expectLater(
        repository.completeReservation(other.id),
        throwsStateError,
      );
    } finally {
      await repository.close();
    }
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:alquiler_vehiculos/models/rental_company.dart';
import 'package:alquiler_vehiculos/models/support_record.dart';
import 'package:alquiler_vehiculos/repositories/local_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDirectory;
  late LocalRentalRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    const channel = MethodChannel('renta/secure_storage');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final value = call.arguments['value'] as String;
          if (call.method == 'encrypt') {
            return 'enc:v1:${base64Encode(utf8.encode(value))}';
          }
          if (call.method == 'decrypt') {
            final data = base64Decode(value.substring('enc:v1:'.length));
            return utf8.decode(data);
          }
          return null;
        });
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('renta-autos-test-');
    repository = LocalRentalRepository(
      databasePath: '${tempDirectory.path}${Platform.pathSeparator}test.db',
    );
    await repository.initialize(AppController.catalogoDemo);
  });

  tearDown(() async {
    await repository.close();
    await tempDirectory.delete(recursive: true);
  });

  test(
    'favorites and reservations remain after reopening the local database',
    () async {
      await repository.setFavorite('car-corolla', true);
      final reservation = await repository.createReservation(
        vehicle: AppController.catalogoDemo.first,
        start: _dayFromNow(1),
        end: _dayFromNow(3),
        company: _company,
        customerName: 'Cliente Demo',
        country: 'Peru',
      );
      final databasePath =
          '${tempDirectory.path}${Platform.pathSeparator}test.db';
      await repository.close();

      repository = LocalRentalRepository(databasePath: databasePath);
      await repository.initialize(AppController.catalogoDemo);

      expect(await repository.favorites(), contains('car-corolla'));
      final reservations = await repository.reservations();
      expect(reservations, hasLength(1));
      expect(reservations.single.id, reservation.id);
      expect(reservations.single.cliente, 'Cliente Demo');
      expect(reservations.single.estado, 'request_pending');
    },
  );

  test(
    'a reservation can be created without network and calculates all charges',
    () async {
      await repository.savePricing(
        const RentalPricing(insuranceCents: 350, serviceFeeCents: 225),
      );
      final reservation = await repository.createReservation(
        vehicle: AppController.catalogoDemo.first,
        start: _dayFromNow(1),
        end: _dayFromNow(3),
        company: _company,
        customerName: 'Cliente Demo',
        country: 'Peru',
      );

      expect(reservation.dias, 2);
      expect(reservation.tarifaDiaria, 140);
      expect(reservation.seguro, 3.5);
      expect(reservation.tasaServicio, 2.25);
      expect(reservation.total, 285.75);
    },
  );

  test('support records persist locally with encrypted payloads', () async {
    final record = SupportRecord(
      id: 'local-ticket-1',
      kind: 'ticket',
      title: 'Consulta de soporte',
      description: 'Necesito ayuda con mi reserva.',
      occurredAt: DateTime(2026, 10, 6, 10),
      location: 'Dirección privada de prueba',
      photoNames: const [],
    );
    await repository.saveSupportRecord(record);
    final databasePath =
        '${tempDirectory.path}${Platform.pathSeparator}test.db';
    await repository.close();
    final db = await databaseFactory.openDatabase(databasePath);
    final rows = await db.query('support_records');
    expect(rows.single['payload'], startsWith('enc:v1:'));
    expect(
      rows.single['payload'],
      isNot(contains('Dirección privada de prueba')),
    );
    await db.close();
    repository = LocalRentalRepository(databasePath: databasePath);
    await repository.initialize(AppController.catalogoDemo);
    final restored = await repository.supportRecords();
    expect(restored.single.description, record.description);
    expect(restored.single.location, record.location);
    expect(restored.single.status, 'open');
  });
  test('profile can be saved and removed on this phone', () async {
    await repository.saveProfile(
      const RentalProfile(name: 'Cliente Demo', country: 'Peru'),
    );
    expect((await repository.profile())?.name, 'Cliente Demo');

    await repository.clearProfile();
    expect(await repository.profile(), isNull);
  });

  test(
    'a previous nearby search is available when the network fails',
    () async {
      await repository.close();
      final response = http.Response(
        jsonEncode({
          'elements': [
            {
              'type': 'node',
              'id': 123,
              'lat': -12.121,
              'lon': -77.03,
              'tags': {'name': 'Local de prueba', 'amenity': 'car_rental'},
            },
          ],
        }),
        200,
      );
      repository = LocalRentalRepository(
        databasePath: '${tempDirectory.path}${Platform.pathSeparator}test.db',
        companySearch: OsmCompanySearch(
          client: MockClient((_) async => response),
        ),
      );
      await repository.initialize(AppController.catalogoDemo);
      final firstSearch = await repository.searchCompanies(
        latitude: -12.121,
        longitude: -77.03,
        kind: 'car',
        radiusMeters: 8000,
      );
      expect(firstSearch.companies, hasLength(1));

      await repository.close();
      final databasePath =
          '${tempDirectory.path}${Platform.pathSeparator}test.db';
      final testDatabase = await databaseFactory.openDatabase(databasePath);
      await testDatabase.update('company_searches', {
        'fetched_at': DateTime.now()
            .subtract(const Duration(minutes: 10))
            .toUtc()
            .toIso8601String(),
      });
      await testDatabase.close();
      repository = LocalRentalRepository(
        databasePath: '${tempDirectory.path}${Platform.pathSeparator}test.db',
        companySearch: OsmCompanySearch(
          client: MockClient(
            (_) async => throw http.ClientException('offline'),
          ),
        ),
      );
      await repository.initialize(AppController.catalogoDemo);
      final offlineSearch = await repository.searchCompanies(
        latitude: -12.121,
        longitude: -77.03,
        kind: 'car',
        radiusMeters: 8000,
      );

      expect(offlineSearch.fromCache, isTrue);
      expect(offlineSearch.companies.single.name, 'Local de prueba');
      expect(offlineSearch.notice, contains('guardados'));
    },
  );
}

DateTime _dayFromNow(int days) {
  final today = DateTime.now();
  return DateTime(today.year, today.month, today.day + days);
}

const _company = RentalCompany(
  id: 'node/123',
  name: 'Local de prueba',
  address: 'Direccion de prueba',
  latitude: -12.121,
  longitude: -77.03,
  distanceMeters: 0,
  primaryType: 'car_rental',
);

import 'package:flutter/services.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:alquiler_vehiculos/app_data.dart';
import 'package:alquiler_vehiculos/data/verified_fleet.dart';
import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/widgets/payment_method_picker.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'driver_licenses_test.dart' show document;
import 'drift_database_test.dart' show seed, reserve;
import 'drift_repository_test.dart' show TestCipher, day;
import 'schema_legacy_helpers.dart';
import 'vehicle_detail_flow_test.dart' show testRealWidgets;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  test('los 20 modelos publicados tienen fuente, moneda admitida y proveedor/sede válidos', () async {
    final fleet = await VerifiedFleet.load();
    expect(fleet.vehicles, hasLength(20));
    expect(fleet.vehicles.where((v) => v.tipo == 'car'), hasLength(12));
    expect(fleet.vehicles.where((v) => v.tipo == 'motorcycle'), hasLength(8));
    expect(fleet.vehicles.map((v) => v.nombre).toSet(), hasLength(20));
    for (final v in fleet.vehicles) {
      final branch = fleet.branches.singleWhere((b) => b.id == v.branchId);
      expect(branch.companyId, v.companyId);
      expect(branch.kinds, contains(v.tipo));
      expect(branch.validationError(), isNull);
      expect(Uri.parse(v.sourceUrl!).scheme, 'https');
      expect(v.currency, isIn(['PEN', 'USD']));
      expect(v.precioDiario, greaterThan(0));
      expect(v.observedOn, '2026-10-29');
      expect(v.imagen, startsWith('assets/fleet/'));
      final bytes = await rootBundle.load(v.imagen);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(100));
      expect(frame.image.height, greaterThan(100));
      frame.image.dispose();
      codec.dispose();
    }
    final tenere = fleet.vehicles.singleWhere(
      (v) => v.id == 'fleet-pmt-tenere',
    );
    expect(tenere.rateForDays(1), 170);
    expect(tenere.rateForDays(4), 160);
    expect(tenere.rateForDays(7), 145);
    expect(tenere.rateForDays(14), 140);
  });

  test('la carga inicial se puede repetir sin duplicar, agrega sedes públicas por dueño y conserva los datos personales', () async {
    final db = AppDatabase(NativeDatabase.memory());
    DriftRentalRepository repo(String owner) => DriftRentalRepository(
      database: db,
      ownerId: owner,
      seedVerifiedFleet: true,
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    final ana = repo('ana');
    final bob = repo('bob');
    try {
      await ana.initialize(AppController.catalogoDemo);
      final fleet = await ana.vehicles();
      expect(fleet, hasLength(20));
      expect(await ana.companyCatalog(), hasLength(2));
      final personal = await ana.saveCatalogCompany(
        CatalogCompany(
          name: 'Mi local personal',
          address: 'Dirección personal 123',
          latitude: -12.1,
          longitude: -77,
          kinds: {'car'},
        ),
      );
      await bob.initialize(AppController.catalogoDemo);
      expect(await bob.companyCatalog(), hasLength(2));
      expect(
        (await bob.companyCatalog()).any((c) => c.id == personal.id),
        isFalse,
      );
      expect(await db.select(db.vehicles).get(), hasLength(20));
      expect(await db.select(db.fleetCompanies).get(), hasLength(2));
      expect(await db.select(db.fleetBranches).get(), hasLength(2));
      final reopened = repo('ana');
      await reopened.initialize(AppController.catalogoDemo);
      expect(await reopened.companyCatalog(), hasLength(3));
      expect(await reopened.vehicles(), hasLength(20));
      final source = (await ana.companyCatalog()).firstWhere(
        (c) => c.isPublishedBranch,
      );
      await expectLater(ana.deleteCatalogCompany(source.id), throwsStateError);
      await expectLater(ana.saveCatalogCompany(source), throwsStateError);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    } finally {
      await db.close();
    }
  });

  test('un proveedor incorrecto se rechaza y la cotización en USD se conserva al cancelar y recargar', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = DriftRentalRepository(
      database: db,
      ownerId: 'ana',
      seedVerifiedFleet: true,
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    try {
      await repo.initialize(AppController.catalogoDemo);
      final vehicle = (await repo.vehicles()).singleWhere(
        (v) => v.id == 'fleet-pmt-tenere',
      );
      final branches = await repo.companyCatalog();
      final license = await repo.saveDriverLicense(
        document(category: 'B-IIb', expiry: 30),
      );
      await repo.saveRegisteredPayment(
        const RegisteredPayment(method: PaymentMethod.cash),
      );
      await repo.savePricing(
        const RentalPricing(insuranceCents: 99999, serviceFeeCents: 99999),
      );
      Future<SolicitudReserva> book(CatalogCompany b) => repo.createReservation(
        vehicle: vehicle,
        start: day(1),
        end: day(8),
        company: b.asPickup('motorcycle'),
        customerName: 'Ana',
        country: 'Perú',
        licenseId: license.id,
        paymentMethod: PaymentMethod.cash,
        approval: ReservationApproval(
          acceptedAt: DateTime.now().toUtc(),
          totalCents: 101500,
        ),
      );
      await expectLater(
        book(
          branches.singleWhere(
            (b) => b.companyId == 'provider:rental-car-peru',
          ),
        ),
        throwsStateError,
      );
      expect(await repo.reservations(), isEmpty);
      final saved = await book(
        branches.singleWhere((b) => b.id == vehicle.branchId),
      );
      expect(saved.currency, 'USD');
      expect(saved.tarifaDiaria, 145);
      expect(saved.total, 1015);
      expect(saved.seguro, 0);
      expect(saved.baseOnly, isTrue);
      expect(saved.quoteContext!['branchId'], vehicle.branchId);
      final other = DriftRentalRepository(
        database: db,
        ownerId: 'bob',
        seedVerifiedFleet: true,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      await other.initialize(AppController.catalogoDemo);
      final cancelled = await repo.cancelReservation(saved.id);
      expect(cancelled.currency, 'USD');
      expect(cancelled.total, 1015);
      expect(cancelled.quoteContext!['sourceUrl'], vehicle.sourceUrl);
      expect(
        (await repo.reservations()).single.empresaNombre,
        'Peru Moto Tours',
      );
    } finally {
      await db.close();
    }
  });

  test('la migración v6 conserva los montos antiguos en soles y los vehículos antiguos sin borrar referencias de reservas', () async {
    final dir = await Directory.systemTemp.createTemp('fleet-v6-');
    final file = File('${dir.path}/database.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    try {
      await seed(db);
      await reserve(db, 'guest');
      await db.customStatement(
        'UPDATE reservations SET customer_name = ?, country = ?',
        [
          await TestCipher().encrypt('Cliente anterior'),
          await TestCipher().encrypt('Perú'),
        ],
      );
      await removeFleetSchema(db);
      await db.customStatement('PRAGMA user_version = 6');
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      final repo = DriftRentalRepository(
        database: db,
        seedVerifiedFleet: true,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      await repo.initialize(AppController.catalogoDemo);
      expect(await repo.vehicles(), hasLength(20));
      final old = (await repo.reservations()).single;
      expect(old.currency, 'PEN');
      expect(old.total, 285.75);
      expect(old.quoteContext, isNull);
      expect(old.vehiculoId, 'car-corolla');
      final legacy = await (db.select(
        db.vehicles,
      )..where((v) => v.id.equals('car-corolla'))).getSingle();
      expect(legacy.archived, isTrue);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    } finally {
      await db.close();
      for (final f in await dir.list().toList()) {
        await f.delete();
      }
      await dir.delete();
    }
  });

  testRealWidgets(
    'el mapa muestra sedes del catálogo fuera del radio de búsqueda con nombres de empresa y sede',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        seedVerifiedFleet: true,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final app = AppController(repository: repo);
      await app.inicializar();
      try {
        await tester.pumpWidget(
          AppScope(
            controller: app,
            child: const MaterialApp(home: Scaffold(body: CompanyMapScreen())),
          ),
        );
        for (var i = 0; i < 10; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pumpAndSettle();
        }
        expect(find.text('Rental Car Perú · La Victoria'), findsWidgets);
        expect(find.text('Todo el catálogo'), findsOneWidget);
        await tester.tap(find.text('Motos'));
        await tester.pumpAndSettle();
        expect(
          find.text('Peru Moto Tours · Cusco · Calle Saphy'),
          findsWidgets,
        );
        expect(find.text('Rental Car Perú · La Victoria'), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        app.dispose();
        await repo.close();
      }
    },
  );

  testRealWidgets(
    'el recojo vinculado abre en Cusco y solo ofrece el proveedor de motos asignado',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        seedVerifiedFleet: true,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final app = AppController(repository: repo);
      await app.inicializar();
      try {
        await tester.pumpWidget(
          AppScope(
            controller: app,
            child: const MaterialApp(
              home: CompanyPickerScreen(
                kind: 'motorcycle',
                requiredBranchId: 'branch:peru-moto-tours-saphy',
              ),
            ),
          ),
        );
        for (var i = 0; i < 10; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pumpAndSettle();
        }
        expect(
          find.text('Peru Moto Tours · Cusco · Calle Saphy'),
          findsWidgets,
        );
        expect(find.text('Rental Car Perú'), findsNothing);
        expect(find.text('Explorar OSM'), findsNothing);
        expect(find.text('Registrar empresa'), findsNothing);
        expect(app.latitude, closeTo(-13.5113017, .000001));
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        app.dispose();
        await repo.close();
      }
    },
  );

  testWidgets(
    'el resumen de pago en USD no llama soles a los dólares ni agrega cargos pendientes',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                child: const Text('Abrir'),
                onPressed: () => showPaymentMethodPicker(
                  context,
                  summary: RentalPaymentSummary(
                    vehicleName: 'Yamaha Ténéré 700',
                    companyName: 'Peru Moto Tours',
                    companyAddress: 'Saphy 819',
                    start: day(1),
                    end: day(8),
                    days: 7,
                    dailyRateCents: 14500,
                    insuranceCents: 0,
                    serviceFeeCents: 0,
                    currency: 'USD',
                    baseOnly: true,
                  ),
                  accounts: const [
                    RegisteredPayment(method: PaymentMethod.cash),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(find.text('US\$ 1015.00'), findsNWidgets(2));
      expect(find.text('S/ 1015.00'), findsNothing);
      expect(find.text('Por confirmar'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );
}

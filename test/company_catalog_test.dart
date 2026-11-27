import 'schema_legacy_helpers.dart';

import 'dart:io';

import 'package:alquiler_vehiculos/app_data.dart';
import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/screens/company_catalog_screen.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'drift_database_test.dart' show seed, reserve;
import 'drift_repository_test.dart' show TestCipher;
import 'vehicle_detail_flow_test.dart' show testRealWidgets;

CatalogCompany entry({
  String id = '',
  String name = 'Empresa de prueba',
  double lat = -12.121,
  Set<String> kinds = const {'car'},
}) => CatalogCompany(
  id: id,
  name: name,
  address: 'Avenida de prueba 123',
  latitude: lat,
  longitude: -77.03,
  kinds: kinds,
  phone: '+51 987654321',
);

void main() {
  test('catalog validates coordinates, types and phone and round-trips without losing data', () {
    final company = entry(kinds: {'car', 'motorcycle'});
    expect(company.validationError(), isNull);
    expect(company.distanceFrom(-12.121, -77.03), 0);
    expect(entry(lat: double.nan).validationError(), isNotNull);
    expect(entry(kinds: {}).validationError(), isNotNull);
    expect(entry(kinds: {'boat'}).validationError(), isNotNull);
    final restored = CatalogCompany.fromJson('catalog:1', company.toJson());
    expect(restored.phone, company.phone);
    expect(restored.kinds, {'car', 'motorcycle'});
    expect(
      restored.asPickup('car').categoryLabel,
      'Tu catálogo · datos declarados',
    );
  });

  test('encrypted catalog is isolated by owner, prevents duplicates and supports safe edits', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final ana = DriftRentalRepository(
      database: db,
      ownerId: 'ana',
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    final bob = DriftRentalRepository(
      database: db,
      ownerId: 'bob',
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    try {
      await ana.initialize(AppController.catalogoDemo);
      await bob.initialize(AppController.catalogoDemo);
      final saved = await ana.saveCatalogCompany(entry());
      expect(await bob.companyCatalog(), isEmpty);
      await expectLater(
        ana.saveCatalogCompany(entry(name: ' EMPRESA   DE PRUEBA ')),
        throwsStateError,
      );
      await expectLater(
        bob.saveCatalogCompany(entry(id: saved.id)),
        throwsStateError,
      );
      await bob.deleteCatalogCompany(saved.id);
      expect(await ana.companyCatalog(), hasLength(1));
      final row = await db.select(db.catalogCompanies).getSingle();
      expect(row.privateData, startsWith('enc:v1:'));
      expect(row.privateData, isNot(contains('Avenida de prueba')));
      await ana.saveCatalogCompany(
        entry(
          id: saved.id,
          name: 'Empresa actualizada',
          kinds: {'car', 'motorcycle'},
        ),
      );
      expect((await ana.companyCatalog()).single.name, 'Empresa actualizada');
      await bob.saveCatalogCompany(entry());
      await ana.deleteCatalogCompany(saved.id);
      expect(await ana.companyCatalog(), isEmpty);
      expect(await bob.companyCatalog(), hasLength(1));
    } finally {
      await db.close();
    }
  });

  test('nearby catalog search is local, filters radius and kind and sorts by distance', () async {
    var externalCalls = 0;
    final repo = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      cipher: TestCipher(),
      legacyLoader: () async => null,
      companySearch: OsmCompanySearch(
        client: MockClient((_) async {
          externalCalls++;
          return http.Response('Unavailable', 503);
        }),
      ),
    );
    final app = AppController(repository: repo);
    try {
      await app.inicializar();
      await app.saveCatalogCompany(entry(name: 'Local cercano'));
      await app.saveCatalogCompany(
        entry(name: 'Local a dos kilómetros', lat: -12.14),
      );
      await app.saveCatalogCompany(entry(name: 'Local lejano', lat: -12.3));
      await app.saveCatalogCompany(
        entry(name: 'Solo motos', kinds: {'motorcycle'}),
      );
      final results = await app.searchCompanyCatalog(
        lat: -12.121,
        lng: -77.03,
        kind: 'car',
        radius: 3000,
      );
      expect(results.map((c) => c.name), [
        'Local cercano',
        'Local a dos kilómetros',
      ]);
      expect(externalCalls, 0);
      final bikes = await app.searchCompanyCatalog(
        lat: -12.121,
        lng: -77.03,
        kind: 'motorcycle',
      );
      expect(bikes.single.name, 'Solo motos');
      expect(externalCalls, 0);
    } finally {
      app.dispose();
      await repo.close();
    }
  });

  test(
    'migration from v5 retains existing profiles and reservation snapshots',
    () async {
      final dir = await Directory.systemTemp.createTemp('catalog-migration-');
      final file = File('${dir.path}/catalog.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        await seed(db);
        await reserve(db, 'guest');
        await db.customStatement('DROP TABLE catalog_companies');
        await removeFleetSchema(db);
        await db.customStatement('PRAGMA user_version = 5');
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        expect(await db.select(db.catalogCompanies).get(), isEmpty);
        expect(
          (await db.select(db.reservations).get()).single.companyName,
          'Local de prueba',
        );
        expect(await db.select(db.profiles).get(), hasLength(2));
        expect(
          (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
            'user_version',
          ),
          8,
        );
        final repo = DriftRentalRepository(
          database: db,
          ownerId: 'guest',
          cipher: TestCipher(),
          legacyLoader: () async => null,
        );
        await repo.initialize(AppController.catalogoDemo);
        await repo.saveCatalogCompany(entry());
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        final reopened = DriftRentalRepository(
          database: db,
          ownerId: 'guest',
          cipher: TestCipher(),
          legacyLoader: () async => null,
        );
        await reopened.initialize(AppController.catalogoDemo);
        expect(
          (await reopened.companyCatalog()).single.name,
          'Empresa de prueba',
        );
      } finally {
        await db.close();
        for (final f in await dir.list().toList()) {
          await f.delete();
        }
        await dir.delete();
      }
    },
  );

  testRealWidgets(
    'a company can be registered, selected for pickup and deleted without losing receipt data',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final app = AppController(repository: repo);
      await app.inicializar();
      RentalCompany? result;
      try {
        await tester.pumpWidget(
          AppScope(
            controller: app,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    child: const Text('Abrir catálogo'),
                    onPressed: () async {
                      result = await Navigator.push<RentalCompany>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CompanyCatalogScreen(
                            controller: app,
                            selectKind: 'car',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Abrir catálogo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Registrar empresa'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('catalog-save')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester
              .widget<FilledButton>(find.byKey(const ValueKey('catalog-save')))
              .onPressed,
          isNull,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('catalog-name')),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.enterText(
          find.byKey(const ValueKey('catalog-name')),
          'Local de prueba UI',
        );
        await tester.enterText(
          find.byKey(const ValueKey('catalog-address')),
          'Dirección de prueba 456',
        );
        await tester.scrollUntilVisible(
          find.byType(CheckboxListTile),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const ValueKey('catalog-save')));
        await tester.tap(find.byKey(const ValueKey('catalog-save')));
        for (
          var i = 0;
          i < 40 && find.byType(CatalogCompanyEditor).evaluate().isNotEmpty;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          await tester.pumpAndSettle();
        }
        expect(find.text('Local de prueba UI'), findsOneWidget);
        await tester.tap(find.text('Usar esta empresa'));
        await tester.pumpAndSettle();
        expect(result!.name, 'Local de prueba UI');
        expect(result!.primaryType, 'catalog_car_rental');
        await app.deleteCatalogCompany(result!.id);
        expect(await repo.companyCatalog(), isEmpty);
        expect(result!.address, 'Dirección de prueba 456');
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        app.dispose();
        await repo.close();
      }
    },
  );
}

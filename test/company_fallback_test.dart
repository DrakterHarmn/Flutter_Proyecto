import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/models/rental_company.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/widgets/manual_company_dialog.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'driver_licenses_test.dart' show document;
import 'drift_repository_test.dart' show TestCipher, day;

Future<void> openDialog(
  WidgetTester tester,
  void Function(RentalCompany?) onResult,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            child: const Text('Abrir'),
            onPressed: () async => onResult(
              await showDialog<RentalCompany>(
                context: context,
                builder: (_) => const ManualCompanyDialog(
                  latitude: -12.1,
                  longitude: -77,
                  kind: 'car',
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('una empresa conocida exige confirmación y coordenadas válidas', (
    tester,
  ) async {
    RentalCompany? result;
    await openDialog(tester, (value) => result = value);
    final submit = find.byKey(const ValueKey('manual-company-confirm'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await tester.enterText(
      find.byKey(const ValueKey('manual-company-name')),
      'Empresa acordada',
    );
    await tester.enterText(
      find.byKey(const ValueKey('manual-company-address')),
      'Avenida del local 123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('manual-company-latitude')),
      'NaN',
    );
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Coordenada inválida'), findsOneWidget);
    expect(result, isNull);
    await tester.enterText(
      find.byKey(const ValueKey('manual-company-latitude')),
      '-12,100',
    );
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(result!.name, 'Empresa acordada');
    expect(result!.address, 'Avenida del local 123');
    expect(result!.latitude, -12.1);
    expect(result!.id, startsWith('manual:'));
    expect(result!.primaryType, 'manual_car_rental');
  });

  testWidgets('cancelar no devuelve ninguna empresa', (tester) async {
    var closed = false;
    RentalCompany? result;
    await openDialog(tester, (value) {
      result = value;
      closed = true;
    });
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(closed, true);
    expect(result, isNull);
  });

  test('un fallo de la búsqueda externa no impide guardar una empresa ingresada a mano', () async {
    final repo = DriftRentalRepository(
      ownerId: 'firebase-uid',
      database: AppDatabase(NativeDatabase.memory()),
      cipher: TestCipher(),
      legacyLoader: () async => null,
      companySearch: OsmCompanySearch(
        client: MockClient((_) async => http.Response('Unavailable', 503)),
      ),
    );
    try {
      await repo.initialize(AppController.catalogoDemo);
      final lookup = await repo.searchCompanies(
        latitude: -12.1,
        longitude: -77,
        kind: 'car',
        radiusMeters: 15000,
      );
      expect(lookup.companies, isEmpty);
      expect(lookup.notice, isNotNull);
      final license = await repo.saveDriverLicense(document());
      await repo.saveRegisteredPayment(
        const RegisteredPayment(method: PaymentMethod.cash),
      );
      const entered = RentalCompany(
        id: 'manual:declared',
        name: 'Empresa acordada',
        address: 'Avenida del local 123',
        latitude: -12.1,
        longitude: -77,
        distanceMeters: 0,
        primaryType: 'manual_car_rental',
      );
      final saved = await repo.createReservation(
        vehicle: AppController.catalogoDemo.first,
        start: day(1),
        end: day(3),
        company: entered,
        customerName: 'Cliente',
        country: 'Peru',
        licenseId: license.id,
        approval: ReservationApproval(
          acceptedAt: DateTime.now().toUtc(),
          totalCents: 28000,
        ),
      );
      expect(saved.lugarId, entered.id);
      expect(saved.empresaNombre, entered.name);
      expect(saved.empresaDireccion, entered.address);
      expect(saved.estado, 'request_pending');
    } finally {
      await repo.close();
    }
  });

  testWidgets(
    'el fallo de búsqueda se muestra sin avisos duplicados y ofrece una empresa real como alternativa',
    (tester) async {
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
        companySearch: OsmCompanySearch(
          client: MockClient((_) async => http.Response('Unavailable', 503)),
        ),
      );
      final app = AppController(repository: repo);
      await app.inicializar();
      try {
        await tester.pumpWidget(
          AppScope(
            controller: app,
            child: const MaterialApp(home: CompanyPickerScreen()),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Explorar OSM'));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
        expect(find.textContaining('error 503'), findsOneWidget);
        expect(find.text('Registrar empresa'), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox());
        app.dispose();
        await repo.close();
      }
    },
  );
}

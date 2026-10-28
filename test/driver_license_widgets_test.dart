import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/models/driver_license.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/screens/driver_licenses_screen.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'driver_licenses_test.dart' show document;
import 'drift_repository_test.dart' show TestCipher, day;

Future<void> settleStorage(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

void main() {
  late DriftRentalRepository repository;
  late AppController controller;
  setUp(() async {
    repository = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    controller = AppController(repository: repository);
    await controller.inicializar();
  });
  tearDown(() async {
    controller.dispose();
    await repository.close();
  });
  testWidgets(
    'profile opens all three license sections without photography controls',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: AppScope(
            controller: controller,
            child: Scaffold(body: PerfilScreen(onOpenHistory: () {})),
          ),
        ),
      );
      await settleStorage(tester);
      await tester.ensureVisible(find.text('Licencia de conducir'));
      await tester.tap(find.text('Licencia de conducir'));
      await settleStorage(tester);
      expect(find.text('Mis licencias'), findsOneWidget);
      for (final title in ['Auto', 'Moto', 'Mototaxi']) {
        await tester.ensureVisible(find.text(title));
        expect(find.text(title), findsOneWidget);
      }
      expect(find.byIcon(Icons.camera_alt), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'edit updates issuer and number; B-IIc is one document in two sections',
    (tester) async {
      final license = await tester.runAsync(
        () => controller.saveLicense(
          document(category: 'B-IIc', issuer: 'Municipalidad de Lima'),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DriverLicenseEditor(
                      controller: controller,
                      vehicle: LicenseVehicle.motorcycle,
                      license: license,
                    ),
                  ),
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await settleStorage(tester);
      await tester.enterText(
        find.byKey(const ValueKey('license-number')),
        'B87654321',
      );
      await tester.enterText(
        find.byKey(const ValueKey('license-issuer')),
        'Municipalidad del Callao',
      );
      await tester.scrollUntilVisible(
        find.text('Guardar licencia'),
        250,
        scrollable: find
            .descendant(
              of: find.byType(DriverLicenseEditor),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Guardar licencia'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await settleStorage(tester);
      expect(controller.licencias.single.number, 'B87654321');
      expect(controller.licencias.single.issuer, 'Municipalidad del Callao');
      await tester.pumpWidget(
        MaterialApp(home: DriverLicensesScreen(controller: controller)),
      );
      await settleStorage(tester);
      expect(find.text('B-IIc · *****4321'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Mototaxi'), 250);
      await settleStorage(tester);
      expect(find.text('B-IIc · *****4321'), findsWidgets);
      expect(controller.licencias, hasLength(1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('new form requires dates and never asks for photos', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DriverLicenseEditor(
          controller: controller,
          vehicle: LicenseVehicle.car,
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const ValueKey('license-number')),
      'Q12345678',
    );
    await tester.enterText(find.byKey(const ValueKey('license-issuer')), 'MTC');
    await tester.scrollUntilVisible(
      find.text('Guardar licencia'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(DriverLicenseEditor),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.runAsync(() async {
      await tester.tap(find.text('Guardar licencia'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settleStorage(tester);
    expect(
      find.text('Completa las fechas de emisión y vencimiento.'),
      findsOneWidget,
    );
    expect(controller.licencias, isEmpty);
    expect(find.textContaining('foto'), findsNothing);
    expect(find.textContaining('reverso'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'booking picker disables insufficient validity and returns eligible document',
    (tester) async {
      await tester.runAsync(
        () => controller.saveLicense(document(number: 'Q11111111', expiry: 2)),
      );
      final valid = await tester.runAsync(
        () => controller.saveLicense(document(number: 'Q22222222', expiry: 3)),
      );
      DriverLicense? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  selected = await showBookingLicensePicker(
                    context,
                    controller: controller,
                    vehicleKind: 'car',
                    start: day(1),
                    end: day(3),
                  );
                },
                child: const Text('Elegir'),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Elegir'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await settleStorage(tester);
      final disabled = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('A-I · *****1111'),
          matching: find.byType(ListTile),
        ),
      );
      expect(disabled.enabled, false);
      expect(disabled.onTap, isNull);
      await tester.tap(find.text('A-I · *****2222'));
      await settleStorage(tester);
      expect(selected!.id, valid!.id);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('delete confirmation removes the document from both sections', (
    tester,
  ) async {
    await tester.runAsync(
      () => controller.saveLicense(
        document(category: 'B-IIc', issuer: 'Municipalidad de Lima'),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: DriverLicensesScreen(controller: controller)),
    );
    await settleStorage(tester);
    await tester.ensureVisible(find.text('Eliminar').first);
    await tester.tap(find.text('Eliminar').first);
    await settleStorage(tester);
    expect(find.text('Eliminar licencia'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settleStorage(tester);

    await settleStorage(tester);
    expect(controller.licencias, isEmpty);
    expect(find.text('B-IIc · *****5678'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}

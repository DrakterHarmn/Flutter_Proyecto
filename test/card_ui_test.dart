import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/screens/payment_accounts_screen.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drift_repository_test.dart' show TestCipher;

void main() {
  testWidgets(
    'una tarjeta Visa se puede registrar y eliminar desde el Perfil en un celular',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final controller = AppController(repository: repo);
      await controller.inicializar();
      try {
        await tester.pumpWidget(
          MaterialApp(home: PaymentAccountsScreen(controller: controller)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('register-visa')));
        await tester.pumpAndSettle();
        for (final field in {
          'payment-holder': 'Cliente Prueba',
          'payment-last4': '1234',
          'payment-expiry-month': '12',
          'payment-expiry-year': '${DateTime.now().year + 1}',
        }.entries) {
          final finder = find.byKey(ValueKey(field.key));
          await tester.ensureVisible(finder);
          await tester.enterText(finder, field.value);
        }
        await tester.ensureVisible(find.byType(CheckboxListTile));
        await tester.tap(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('save-payment-account')),
        );
        await tester.tap(find.byKey(const ValueKey('save-payment-account')));
        await tester.pumpAndSettle();
        expect(controller.registeredPayments.single.last4, '1234');
        expect(controller.metodoPagoPreferido, PaymentMethod.visa);
        expect(find.text('Registrado'), findsOneWidget);
        await tester.ensureVisible(find.text('Eliminar'));
        await tester.tap(find.text('Eliminar'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
        await tester.pumpAndSettle();
        expect(controller.registeredPayments, isEmpty);
        expect(await repo.registeredPayments(), isEmpty);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        controller.dispose();
        await repo.close();
      }
    },
  );
}

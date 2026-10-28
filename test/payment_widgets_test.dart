import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/widgets/payment_method_picker.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drift_repository_test.dart' show TestCipher;

void main() {
  testWidgets(
    'profile payment choice persists and updates the visible preference',
    (tester) async {
      final repository = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final controller = AppController(repository: repository);
      await controller.inicializar();
      await tester.pumpWidget(
        MaterialApp(
          home: AppScope(
            controller: controller,
            child: Scaffold(body: PerfilScreen(onOpenHistory: () {})),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Métodos de pago'));
      await tester.tap(find.text('Métodos de pago'));
      await tester.pumpAndSettle();
      for (final label in ['Visa', 'Yape', 'Plin', 'Efectivo']) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('Yape'));
      await tester.pumpAndSettle();
      expect(controller.metodoPagoPreferido, PaymentMethod.yape);
      expect(await repository.preferredPayment(), PaymentMethod.yape);
      expect(find.text('Yape'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      await repository.close();
    },
  );

  testWidgets('payment selection fits a phone and returns the chosen method', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    PaymentMethod? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                selected = await showPaymentMethodPicker(context);
              },
              child: const Text('Elegir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Elegir'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Efectivo'));
    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();
    expect(selected, PaymentMethod.cash);
    expect(tester.takeException(), isNull);
  });
}

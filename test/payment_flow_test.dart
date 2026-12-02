import 'package:alquiler_vehiculos/models/registered_payment.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/widgets/payment_method_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final summary = RentalPaymentSummary(
  vehicleName: 'Vehículo seleccionado',
  companyName: 'Empresa seleccionada',
  companyAddress: 'Dirección de recojo',
  start: DateTime(2026, 11, 1),
  end: DateTime(2026, 11, 4),
  days: 3,
  dailyRateCents: 12000,
  insuranceCents: 350,
  serviceFeeCents: 225,
);

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

final testAccounts = [
  RegisteredPayment(
    method: PaymentMethod.visa,
    holder: 'Cliente Prueba',
    last4: '1234',
    expiryMonth: 12,
    expiryYear: DateTime.now().year + 1,
  ),
  const RegisteredPayment(method: PaymentMethod.yape, phone: '987654321'),
  const RegisteredPayment(method: PaymentMethod.plin, phone: '912345678'),
  const RegisteredPayment(method: PaymentMethod.cash),
];

void main() {
  for (final brightness in Brightness.values) {
    for (final method in PaymentMethod.values) {
      testWidgets(
        '${method.id} usa una cotización real y exige la selección final en $brightness',
        (tester) async {
          phone(tester);
          PaymentMethod? result;
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(brightness: brightness, useMaterial3: true),
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    child: const Text('Abrir'),
                    onPressed: () async {
                      result = await showPaymentMethodPicker(
                        context,
                        summary: summary,
                        accounts: testAccounts,
                      );
                    },
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Abrir'));
          await tester.pumpAndSettle();
          expect(find.text('Vehículo seleccionado'), findsOneWidget);
          expect(find.text('Empresa seleccionada'), findsOneWidget);
          expect(find.text('S/ 365.75'), findsOneWidget);
          await tester.tap(find.byKey(const ValueKey('payment-next')));
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<FilledButton>(
                  find.byKey(const ValueKey('payment-next')),
                )
                .onPressed,
            isNull,
          );
          final tile = find.byKey(ValueKey('payment-method-${method.id}'));
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pumpAndSettle();
          expect(result, isNull);
          await tester.tap(find.byKey(const ValueKey('payment-next')));
          await tester.pumpAndSettle();
          expect(find.text('Pago por coordinar'), findsOneWidget);
          expect(find.byType(TextField), findsNothing);
          expect(find.text('Pago exitoso'), findsNothing);
          expect(find.text('Reserva confirmada'), findsNothing);
          await tester.tap(find.byKey(const ValueKey('payment-save')));
          await tester.pumpAndSettle();
          expect(result, method);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'volver conserva la selección; cerrar no devuelve ningún método de pago',
    (tester) async {
      phone(tester);
      PaymentMethod? result;
      var closed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                child: const Text('Abrir'),
                onPressed: () async {
                  result = await showPaymentMethodPicker(
                    context,
                    initial: PaymentMethod.visa,
                    summary: summary,
                    accounts: testAccounts,
                  );
                  closed = true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('payment-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('payment-method-yape')));
      await tester.tap(find.byKey(const ValueKey('payment-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('payment-back')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('payment-next')));
      await tester.pumpAndSettle();
      expect(find.text('Yape'), findsOneWidget);
      expect(closed, false);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const ValueKey('payment-back')));
        await tester.pumpAndSettle();
      }
      expect(closed, true);
      expect(result, isNull);
    },
  );

  testWidgets(
    'una solicitud cancelada no queda con pago pendiente y conserva su referencia real',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PaymentCoordinationCard(
              method: PaymentMethod.cash,
              reference: 'local-real-id',
              cancelled: true,
            ),
          ),
        ),
      );
      expect(find.text('Solicitud cancelada'), findsOneWidget);
      expect(find.text('Pago por coordinar'), findsNothing);
      expect(
        find.text('Referencia de solicitud: local-real-id'),
        findsOneWidget,
      );
    },
  );
}

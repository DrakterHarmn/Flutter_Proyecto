import 'schema_legacy_helpers.dart';

import 'dart:io';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/widgets/payment_method_picker.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'driver_licenses_test.dart' show document;
import 'drift_repository_test.dart' show TestCipher, company, day;
import 'drift_database_test.dart' show seed, reserve;

void main() {
  const yape = RegisteredPayment(
    method: PaymentMethod.yape,
    phone: '987654321',
  );
  test('las tarjetas validan el vencimiento y solo aceptan cuatro dígitos', () {
    RegisteredPayment card(String last4, int year) => RegisteredPayment(
      method: PaymentMethod.visa,
      holder: 'Cliente Prueba',
      last4: last4,
      expiryMonth: 12,
      expiryYear: year,
    );
    expect(card('1234', DateTime.now().year + 1).validationError(), isNull);
    expect(
      card('4111111111111111', DateTime.now().year + 1).validationError(),
      isNotNull,
    );
    expect(card('1234', DateTime.now().year - 1).validationError(), isNotNull);
    expect(
      const RegisteredPayment(
        method: PaymentMethod.plin,
        phone: '123',
      ).validationError(),
      isNotNull,
    );
    expect(yape.description, contains('987 *** 321'));
  });

  test('la billetera cifrada sobrevive al reabrir, cambiar de dueño, editar y borrar el perfil', () async {
    final directory = await Directory.systemTemp.createTemp('renta-wallet-');
    final file = File('${directory.path}/db.sqlite');
    DriftRentalRepository open(String owner) => DriftRentalRepository(
      database: AppDatabase(NativeDatabase(file)),
      ownerId: owner,
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    var repo = open('uid-a');
    try {
      await repo.initialize(AppController.catalogoDemo);
      await repo.saveRegisteredPayment(yape);
      await repo.saveRegisteredPayment(
        const RegisteredPayment(method: PaymentMethod.yape, phone: '912345678'),
      );
      expect(await repo.registeredPayments(), hasLength(1));
      await repo.clearProfile();
      final row = await (repo.database.select(
        repo.database.profiles,
      )..where((p) => p.id.equals('uid-a'))).getSingle();
      expect(row.savedPaymentsData, startsWith('enc:v1:'));
      expect(row.savedPaymentsData, isNot(contains('912345678')));
      await repo.close();
      repo = open('uid-b');
      await repo.initialize(AppController.catalogoDemo);
      expect(await repo.registeredPayments(), isEmpty);
      await repo.close();
      repo = open('uid-a');
      await repo.initialize(AppController.catalogoDemo);
      expect((await repo.registeredPayments()).single.phone, '912345678');
      await repo.deleteRegisteredPayment(PaymentMethod.yape);
      expect(await repo.registeredPayments(), isEmpty);
      expect(await repo.preferredPayment(), isNull);
    } finally {
      await repo.close();
      await directory.delete(recursive: true);
    }
  });

  test(
    'la reserva exige un pago registrado y conserva sus datos aunque se borre',
    () async {
      final repo = DriftRentalRepository(
        ownerId: 'uid-a',
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      try {
        await repo.initialize(AppController.catalogoDemo);
        await repo.saveDriverLicense(document());
        Future<dynamic> book({RegisteredPayment? snapshot}) =>
            repo.createReservation(
              vehicle: AppController.catalogoDemo.first,
              start: day(1),
              end: day(3),
              company: company,
              customerName: 'Cliente',
              country: 'Peru',
              paymentMethod: PaymentMethod.yape,
              registeredPayment: snapshot,
              approval: ReservationApproval(
                acceptedAt: DateTime.now().toUtc(),
                totalCents: 28000,
              ),
            );
        await expectLater(book(), throwsStateError);
        await repo.saveRegisteredPayment(yape);
        await expectLater(
          book(
            snapshot: const RegisteredPayment(
              method: PaymentMethod.yape,
              phone: '912345678',
            ),
          ),
          throwsStateError,
        );
        await book(snapshot: yape);
        final row = await repo.database
            .select(repo.database.reservations)
            .getSingle();
        expect(row.savedPaymentSnapshot, startsWith('enc:v1:'));
        await repo.deleteRegisteredPayment(PaymentMethod.yape);
        expect(
          (await repo.reservations()).single.registeredPayment!.phone,
          yape.phone,
        );
        await expectLater(book(snapshot: yape), throwsStateError);
        expect(await repo.reservations(), hasLength(1));
      } finally {
        await repo.close();
      }
    },
  );

  test('la migración al esquema 4 conserva las solicitudes antiguas y no inventa tarjetas', () async {
    final directory = await Directory.systemTemp.createTemp(
      'wallet-migration-',
    );
    final file = File('${directory.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    try {
      await seed(db);
      await reserve(db, 'guest');
      await db.customStatement(
        "UPDATE profiles SET preferred_payment = 'visa' WHERE id = 'guest'",
      );
      await db.customStatement(
        'ALTER TABLE profiles DROP COLUMN saved_payments_data',
      );
      await db.customStatement(
        'ALTER TABLE reservations DROP COLUMN saved_payment_snapshot',
      );
      await db.customStatement('DROP TABLE catalog_companies');
      await removeFleetSchema(db);
      await db.customStatement('PRAGMA user_version = 4');
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      final row = await db.select(db.reservations).getSingle();
      expect(row.id, 'local-original');
      expect(row.savedPaymentSnapshot, isNull);
      final profile = await (db.select(
        db.profiles,
      )..where((p) => p.id.equals('guest'))).getSingle();
      expect(profile.preferredPayment, 'visa');
      expect(profile.savedPaymentsData, isNull);
      expect(db.schemaVersion, 8);
    } finally {
      await db.close();
      await directory.delete(recursive: true);
    }
  });

  testWidgets(
    'la reserva muestra solo cuentas registradas y oculta sus datos',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                child: const Text('Abrir'),
                onPressed: () =>
                    showPaymentMethodPicker(context, accounts: const [yape]),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('payment-method-yape')), findsOneWidget);
      for (final id in ['visa', 'plin', 'cash']) {
        expect(find.byKey(ValueKey('payment-method-$id')), findsNothing);
      }
      expect(find.text(yape.description), findsOneWidget);
      expect(find.textContaining('987654321'), findsNothing);
    },
  );

  testWidgets(
    'una billetera vacía no ofrece métodos sin registrar y no deja continuar',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                child: const Text('Abrir'),
                onPressed: () => showPaymentMethodPicker(
                  context,
                  initial: PaymentMethod.visa,
                  accounts: const [],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No tienes métodos vigentes'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('payment-next')))
            .onPressed,
        isNull,
      );
      expect(find.byKey(const ValueKey('payment-method-visa')), findsNothing);
    },
  );
}

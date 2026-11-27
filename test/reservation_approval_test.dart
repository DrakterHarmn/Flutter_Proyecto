import 'schema_legacy_helpers.dart';

import 'package:alquiler_vehiculos/models/payment_method.dart';

import 'dart:io';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/widgets/reservation_review.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'driver_licenses_test.dart' show document;
import 'drift_repository_test.dart' show TestCipher, company, day;
import 'drift_database_test.dart' show seed, reserve;

void main() {
  test(
    'controller and signed account cannot save without user acceptance',
    () async {
      final repo = DriftRentalRepository(
        ownerId: 'firebase-uid-a',
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final controller = AppController(repository: repo);
      try {
        await controller.inicializar();
        await controller.saveLicense(document());
        await expectLater(
          controller.createReservation(
            vehicle: AppController.catalogoDemo.first,
            start: day(1),
            end: day(3),
            company: company,
            customerName: 'Cliente',
            country: 'Peru',
          ),
          throwsStateError,
        );
        await expectLater(
          repo.createReservation(
            vehicle: AppController.catalogoDemo.first,
            start: day(1),
            end: day(3),
            company: company,
            customerName: 'Cliente',
            country: 'Peru',
          ),
          throwsStateError,
        );
        expect(await repo.reservations(), isEmpty);
      } finally {
        controller.dispose();
        await repo.close();
      }
    },
  );

  test(
    'changed charges require fresh acceptance and do not create a request',
    () async {
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      try {
        await repo.initialize(AppController.catalogoDemo);
        await repo.saveDriverLicense(document());
        await repo.saveRegisteredPayment(
          const RegisteredPayment(method: PaymentMethod.cash),
        );
        final approval = ReservationApproval(
          acceptedAt: DateTime.now().toUtc(),
          totalCents: 28000,
        );
        await repo.savePricing(const RentalPricing(serviceFeeCents: 500));
        await expectLater(
          repo.createReservation(
            vehicle: AppController.catalogoDemo.first,
            start: day(1),
            end: day(3),
            company: company,
            customerName: 'Cliente',
            country: 'Peru',
            approval: approval,
          ),
          throwsStateError,
        );
        expect(await repo.reservations(), isEmpty);
      } finally {
        await repo.close();
      }
    },
  );

  test(
    'encrypted acceptance survives reopening, cancellation and owner changes',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'request-acceptance-',
      );
      final file = File('${directory.path}/test.sqlite');
      DriftRentalRepository open(String owner) => DriftRentalRepository(
        database: AppDatabase(NativeDatabase(file)),
        ownerId: owner,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      var repo = open('firebase-uid-a');
      try {
        await repo.initialize(AppController.catalogoDemo);
        await repo.saveDriverLicense(document());
        await repo.saveRegisteredPayment(
          const RegisteredPayment(method: PaymentMethod.cash),
        );
        final acceptedAt = DateTime.now().toUtc();
        final booking = await repo.createReservation(
          vehicle: AppController.catalogoDemo.first,
          start: day(1),
          end: day(3),
          company: company,
          customerName: 'Cliente',
          country: 'Peru',
          approval: ReservationApproval(
            acceptedAt: acceptedAt,
            totalCents: 28000,
          ),
        );
        final row = await repo.database
            .select(repo.database.reservations)
            .getSingle();
        expect(row.approvalData, startsWith('enc:v1:'));
        expect(row.approvalData, isNot(contains('acceptedAt')));
        await repo.close();
        repo = open('firebase-uid-a');
        await repo.initialize(AppController.catalogoDemo);
        final restored = (await repo.reservations()).single;
        expect(restored.approval!.acceptedAt, acceptedAt);
        expect(restored.approval!.totalCents, 28000);
        expect(
          restored.approval!.termsVersion,
          ReservationApproval.currentTermsVersion,
        );
        final cancelled = await repo.cancelReservation(booking.id);
        expect(cancelled.approval!.acceptedAt, acceptedAt);
        await repo.close();
        repo = open('firebase-uid-b');
        await repo.initialize(AppController.catalogoDemo);
        expect(await repo.reservations(), isEmpty);
      } finally {
        await repo.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'schema 3 migration preserves history without inventing acceptance',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'approval-migration-',
      );
      final file = File('${directory.path}/test.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        await seed(db);
        await reserve(db, 'guest');
        await db.customStatement(
          'ALTER TABLE reservations DROP COLUMN approval_data',
        );
        await db.customStatement(
          'ALTER TABLE profiles DROP COLUMN saved_payments_data',
        );
        await db.customStatement(
          'ALTER TABLE reservations DROP COLUMN saved_payment_snapshot',
        );
        await db.customStatement('DROP TABLE catalog_companies');
        await removeFleetSchema(db);
        await db.customStatement('PRAGMA user_version = 3');
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        final restored = await db.select(db.reservations).getSingle();
        expect(restored.id, 'local-original');
        expect(restored.totalCents, 28575);
        expect(restored.approvalData, isNull);
        expect(
          (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
            'user_version',
          ),
          8,
        );
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );

  testWidgets(
    'both boxes are initially unchecked; only explicit consent returns approval',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      ReservationApproval? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showDialog<ReservationApproval>(
                    context: context,
                    builder: (_) => const ReservationReviewDialog(
                      summary: 'Cliente, fechas, empresa y forma de pago. Total S/ 280.00',
                      totalCents: 28000,
                    ),
                  );
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(FilledButton, 'Enviar solicitud');
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await tester.ensureVisible(find.byType(CheckboxListTile).first);
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await tester.ensureVisible(find.byType(CheckboxListTile).last);
      await tester.tap(find.byType(CheckboxListTile).last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(result!.totalCents, 28000);
      expect(result!.termsVersion, ReservationApproval.currentTermsVersion);
      expect(tester.takeException(), isNull);
    },
  );
}

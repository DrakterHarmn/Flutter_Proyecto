import 'dart:convert';

import 'package:alquiler_vehiculos/models/reservation_approval.dart';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/services/app_analytics.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/widgets/analytics_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'driver_licenses_test.dart' show document;
import 'drift_repository_test.dart' show TestCipher, company, day;

class RecordedAnalytics implements AnalyticsSink {
  final screens = <AppScreen>[];
  final events = <Map<String, Object>>[];
  bool fail = false;
  @override
  Future<void> screen(AppScreen screen) async {
    if (fail) throw StateError('offline');
    screens.add(screen);
  }

  @override
  Future<void> event(String name, Map<String, Object> parameters) async {
    if (fail) throw StateError('offline');
    events.add({'event': name, ...parameters});
  }
}

class FailedFavoriteRepository extends DriftRentalRepository {
  FailedFavoriteRepository()
    : super(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
  @override
  Future<void> setFavorite(String vehicleId, bool favorite) async =>
      throw StateError('storage failed');
}

void main() {
  test('analytics failure never throws into the business operation', () async {
    final sink = RecordedAnalytics()..fail = true;
    final analytics = AppAnalytics(sink: sink);
    await analytics.screen(AppScreen.home);
    await analytics.favoriteChanged('car-corolla', true);
    await analytics.reservationSaved('car', 2);
  });
  test(
    'events follow successful writes and exclude customer and license data',
    () async {
      final sink = RecordedAnalytics();
      final analytics = AppAnalytics(sink: sink);
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final controller = AppController(repository: repo, analytics: analytics);
      try {
        await controller.inicializar();
        await controller.saveLicense(document());
        await controller.alternarFavorito('car-corolla');
        await controller.alternarFavorito('car-corolla');
        final booking = await controller.createReservation(
          vehicle: AppController.catalogoDemo.first,
          approval: ReservationApproval(
            acceptedAt: DateTime.now().toUtc(),
            totalCents: 28000,
          ),
          start: day(1),
          end: day(3),
          company: company,
          customerName: 'PRIVATE CUSTOMER',
          country: 'PRIVATE COUNTRY',
        );
        await controller.cancelReservation(booking.id);
        expect(sink.events.map((e) => e['event']), [
          'favorite_added',
          'favorite_removed',
          'reservation_request_saved',
          'reservation_request_cancelled',
        ]);
        expect(sink.events[2], {
          'event': 'reservation_request_saved',
          'vehicle_type': 'car',
          'rental_days': 2,
        });
        final encoded = jsonEncode(sink.events);
        for (final value in [
          'PRIVATE CUSTOMER',
          'PRIVATE COUNTRY',
          'Q12345678',
          booking.id,
          company.name,
        ]) {
          expect(encoded, isNot(contains(value)));
        }
      } finally {
        controller.dispose();
        await repo.close();
      }
    },
  );
  test('a failed write produces no success event', () async {
    final repo = FailedFavoriteRepository();
    final sink = RecordedAnalytics();
    final controller = AppController(
      repository: repo,
      analytics: AppAnalytics(sink: sink),
    );
    try {
      await controller.inicializar();
      await controller.alternarFavorito('car-corolla');
      expect(controller.error, isNotNull);
      expect(sink.events, isEmpty);
    } finally {
      controller.dispose();
      await repo.close();
    }
  });
  test('reservation remains saved if Analytics is unavailable', () async {
    final repo = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    final controller = AppController(
      repository: repo,
      analytics: AppAnalytics(sink: RecordedAnalytics()..fail = true),
    );
    try {
      await controller.inicializar();
      await controller.saveLicense(document());
      await controller.createReservation(
        vehicle: AppController.catalogoDemo.first,
        approval: ReservationApproval(
          acceptedAt: DateTime.now().toUtc(),
          totalCents: 28000,
        ),
        start: day(1),
        end: day(3),
        company: company,
        customerName: 'Cliente',
        country: 'Peru',
      );
      expect(await repo.reservations(), hasLength(1));
      expect(controller.error, isNull);
    } finally {
      controller.dispose();
      await repo.close();
    }
  });
  testWidgets(
    'screen tracking follows selected tabs, detail and back, without rebuild duplicates',
    (tester) async {
      final sink = RecordedAnalytics();
      final analytics = AppAnalytics(sink: sink);
      final tab = ValueNotifier(AppScreen.home);
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [analytics.routes],
          home: ValueListenableBuilder(
            valueListenable: tab,
            builder: (context, screen, _) => AnalyticsScreen(
              analytics: analytics,
              screen: screen,
              child: Builder(
                builder: (context) => Scaffold(
                  body: Column(
                    children: [
                      TextButton(
                        onPressed: () => tab.value = AppScreen.profile,
                        child: const Text('Perfil'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AnalyticsScreen(
                              analytics: analytics,
                              screen: AppScreen.vehicleDetail,
                              child: Scaffold(
                                appBar: AppBar(),
                                body: const Text('Detalle'),
                              ),
                            ),
                          ),
                        ),
                        child: const Text('Abrir'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(sink.screens, [AppScreen.home]);
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(sink.screens, [AppScreen.home, AppScreen.profile]);
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(sink.screens, hasLength(2));
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(sink.screens.last, AppScreen.vehicleDetail);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(sink.screens, [
        AppScreen.home,
        AppScreen.profile,
        AppScreen.vehicleDetail,
        AppScreen.profile,
      ]);
      await tester.pumpWidget(const SizedBox());
      tab.dispose();
    },
  );
}

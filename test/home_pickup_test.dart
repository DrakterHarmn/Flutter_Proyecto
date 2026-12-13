import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/theme/app_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drift_repository_test.dart' show TestCipher;

void main() {
  // Drift hace trabajo asíncrono real: todo corre fuera del reloj simulado.
  testWidgets(
    'la fila de recojo lista empresas, filtra y abre el mapa',
    (tester) => tester.runAsync(() async {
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
      var mapOpened = 0;
      try {
        await tester.pumpWidget(
          AppScope(
            controller: app,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: Scaffold(
                body: CatalogoScreen(onOpenMap: () => mapOpened++),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('home-pickup')));
        await tester.pumpAndSettle();
        expect(find.text('Ver sedes en el mapa'), findsOneWidget);
        // La empresa de autos publicada aparece como opción con su flota.
        final option = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Rental Car Perú'),
        );
        expect(option, findsOneWidget);
        await tester.tap(option);
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.textContaining('resultado(s)'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('home-pickup')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ver sedes en el mapa'));
        await tester.pumpAndSettle();
        expect(mapOpened, 1);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        app.dispose();
        await repo.close();
      }
    }),
  );
}

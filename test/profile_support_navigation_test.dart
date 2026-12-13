import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/data/usuario.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/theme/app_theme.dart';

void main() {
  testWidgets(
    'Inicio saluda con el primer nombre y tocar el avatar abre el Perfil',
    (tester) async {
      final controller = AppController(
        usuario: const Usuario(nombre: 'Ana Torres'),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: AppScope(controller: controller, child: const InicioScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hola, Ana'), findsOneWidget);
      expect(find.text('AT'), findsOneWidget);
      await tester.tap(find.text('AT'));
      await tester.pumpAndSettle();
      expect(find.text('MI CUENTA'), findsOneWidget);
      await tester.ensureVisible(find.text('Historial de reservas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Historial de reservas'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SegmentedButton<String>>(
              find.byType(SegmentedButton<String>),
            )
            .selected,
        {'history'},
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('un nombre vacío muestra Hola sin fallar', (tester) async {
    final controller = AppController(usuario: const Usuario(nombre: ''));
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AppScope(controller: controller, child: const InicioScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hola'), findsOneWidget);
    expect(find.text('Hola,'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'el botón de emergencia abre una hoja con números públicos que se pueden copiar',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SoporteScreen()));
      await tester.tap(find.text('Emergencia'));
      await tester.pumpAndSettle();
      expect(find.text('Números de emergencia'), findsOneWidget);
      expect(find.text('105'), findsOneWidget);
      expect(find.text('116'), findsOneWidget);
      expect(find.text('106'), findsOneWidget);
    },
  );

  testWidgets(
    'las filas de contacto de soporte están desactivadas y no navegan',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SoporteScreen()));
      await tester.pumpAndSettle();
      for (final label in ['Teléfono', 'WhatsApp', 'Correo']) {
        final tile = tester.widget<ListTile>(
          find
              .ancestor(of: find.text(label), matching: find.byType(ListTile))
              .first,
        );
        expect(tile.enabled, isFalse);
        expect(tile.onTap, isNull);
        await tester.tap(find.text(label));
        await tester.pump();
      }
      expect(find.text('Números de emergencia'), findsNothing);
      expect(find.byType(SoporteScreen), findsOneWidget);
    },
  );
}

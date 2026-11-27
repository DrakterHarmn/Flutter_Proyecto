import 'package:alquiler_vehiculos/screens/auth_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('login validates fields before contacting Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();
    expect(find.text('Introduce un correo válido'), findsOneWidget);
    expect(find.text('Usa al menos 1 caracteres'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration requires a name and a stronger password', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.ensureVisible(find.byKey(const ValueKey('auth-switch')));
    await tester.tap(find.byKey(const ValueKey('auth-switch')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Crear cuenta'));
    await tester.tap(find.text('Crear cuenta'));
    await tester.pump();
    expect(find.text('Introduce tu nombre'), findsOneWidget);
    expect(find.text('Usa al menos 8 caracteres'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('password reset requires email and does not need a password', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.ensureVisible(find.text('¿Olvidaste tu contraseña?'));
    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.pump();
    expect(
      find.text('Introduce tu correo para recuperar la contraseña.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

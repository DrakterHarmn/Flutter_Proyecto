import 'package:alquiler_vehiculos/screens/auth_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
    'el inicio de sesión valida los campos antes de contactar a Firebase',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pump();
      expect(find.text('Introduce un correo válido'), findsOneWidget);
      expect(find.text('Usa al menos 1 caracteres'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('el registro exige nombre y una contraseña más segura', (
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

  testWidgets('recuperar la contraseña exige correo y no pide contraseña', (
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

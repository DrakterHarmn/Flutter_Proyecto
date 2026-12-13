import 'dart:io';

import 'package:flutter/services.dart';
import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/data/usuario.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/models/driver_license.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/screens/customer_profile_screen.dart';
import 'package:alquiler_vehiculos/screens/driver_licenses_screen.dart';
import 'package:alquiler_vehiculos/app_data.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drift_repository_test.dart' show TestCipher;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
  });
  late DriftRentalRepository repo;
  late AppController app;
  final today = DateUtils.dateOnly(DateTime.now());
  final start = today.add(const Duration(days: 1));
  final end = today.add(const Duration(days: 4));

  Future<DriverLicense> license(String category, {int expiry = 365}) =>
      app.saveLicense(
        DriverLicense(
          number: category.startsWith('A') ? 'A12345678' : 'B12345678',
          category: category,
          issuer: 'Entidad de prueba',
          issuedAt: today.subtract(const Duration(days: 365)),
          expiresAt: today.add(Duration(days: expiry)),
        ),
      );

  Future<void> mount(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      AppScope(
        controller: app,
        child: MaterialApp(
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() async {
    repo = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      ownerId: 'detail-user',
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    app = AppController(
      repository: repo,
      usuario: const Usuario(nombre: 'Ana Registro', correo: 'ana@example.com'),
    );
    await app.inicializar();
  });

  tearDown(() async {
    app.dispose();
    await repo.close();
  });

  testRealWidgets('una licencia válida se reutiliza sin mostrar el selector', (
    tester,
  ) async {
    final saved = await license('A-I');
    DriverLicense? selected;
    await mount(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            child: const Text('Continuar'),
            onPressed: () async {
              selected = await showBookingLicensePicker(
                context,
                controller: app,
                vehicleKind: 'car',
                start: start,
                end: end,
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(selected!.id, saved.id);
    expect(find.text('Licencia para auto'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testRealWidgets(
    'una licencia de moto no puede saltarse los requisitos de auto; el editor es para auto',
    (tester) async {
      await license('B-IIb');
      await mount(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              child: const Text('Continuar'),
              onPressed: () => showBookingLicensePicker(
                context,
                controller: app,
                vehicleKind: 'car',
                start: start,
                end: end,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Licencia para auto'), findsOneWidget);
      await tester.tap(find.text('Agregar licencia de auto'));
      await tester.pumpAndSettle();
      expect(find.text('Agregar licencia de auto'), findsOneWidget);
      expect(
        tester
            .widget<DriverLicenseEditor>(find.byType(DriverLicenseEditor))
            .vehicle,
        LicenseVehicle.car,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testRealWidgets(
    'una licencia que vence antes de la devolución sigue exigiendo corrección',
    (tester) async {
      await license('A-I', expiry: 2);
      await mount(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              child: const Text('Continuar'),
              onPressed: () => showBookingLicensePicker(
                context,
                controller: app,
                vehicleKind: 'car',
                start: start,
                end: end,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Licencia para auto'), findsOneWidget);
      expect(
        find.text('No cubre todas las fechas del alquiler.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testRealWidgets(
    'el perfil usa el nombre de la cuenta, exige país y conserva los demás datos',
    (tester) async {
      await mount(tester, const Scaffold(body: SizedBox()));
      final context = tester.element(find.byType(Scaffold));
      Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => CustomerProfileScreen(controller: app),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const ValueKey('profile-name')))
            .controller!
            .text,
        'Ana Registro',
      );
      await tester.tap(find.text('Guardar perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Indica tu país.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-country-picker')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('country-search')),
        'Chile',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('country-CL')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar perfil'));
      await tester.pumpAndSettle();
      expect((await repo.profile())!.country, 'Chile');
      expect((await repo.profile())!.name, 'Ana Registro');
      expect((await repo.profile())!.email, 'ana@example.com');
      expect(tester.takeException(), isNull);
    },
  );

  testRealWidgets(
    'el detalle pasa a la empresa sin diálogo del cliente y el comprobante guarda los datos del perfil',
    (tester) async {
      await license('A-I');
      await app.saveProfile(
        const RentalProfile(
          name: 'Ana Perfil',
          country: 'Chile',
          phone: '987654321',
        ),
      );
      await app.saveRegisteredPayment(
        const RegisteredPayment(method: PaymentMethod.cash),
      );
      await mount(
        tester,
        DetalleScreen(
          vehicle: app.vehiculos.firstWhere((v) => v.id == 'car-corolla'),
          initialRange: DateTimeRange(start: start, end: end),
        ),
      );
      expect(find.text('Continuar'), findsOneWidget);
      expect(find.text('S/ 420.00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pickup-company')));
      // "Tu reserva" carga licencias y pagos con trabajo asíncrono real.
      for (
        var i = 0;
        i < 60 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        await tester.pumpAndSettle();
      }
      await tester.pumpAndSettle();
      expect(find.byType(ReservationCheckoutScreen), findsOneWidget);
      // Sin ventanas intermedias: licencia y perfil se rellenan solos.
      expect(find.text('Licencia para auto'), findsNothing);
      expect(find.text('Datos para la reserva'), findsNothing);
      expect(find.text('Ana Perfil (Chile)'), findsOneWidget);
      expect(find.textContaining('Licencia A-I'), findsOneWidget);
      // El único pago registrado queda elegido.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('checkout-pay-cash')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const ValueKey('checkout-pay-cash')))
            .selected,
        isTrue,
      );
      // El vehículo de prueba no tiene sede: el botón lleva al paso pendiente.
      expect(find.text('Completar: Recojo'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('checkout-submit')));
      await tester.pumpAndSettle();
      expect(find.byType(CompanyPickerScreen), findsOneWidget);
      Navigator.pop(
        tester.element(find.byType(CompanyPickerScreen)),
        const RentalCompany(
          id: 'manual:test',
          name: 'Empresa de prueba',
          address: 'Dirección de prueba',
          latitude: -12.12,
          longitude: -77.03,
          distanceMeters: 0,
          primaryType: 'manual_car_rental',
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Empresa de prueba'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Empresa de prueba'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Todo listo para enviar'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Acepta las condiciones'), findsOneWidget);
      for (final key in ['checkout-accept-request', 'checkout-accept-amount']) {
        await tester.scrollUntilVisible(
          find.byKey(ValueKey(key)),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Checkbox),
          ),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Enviar solicitud'));
      await tester.pumpAndSettle();
      // Native SQLite completion doesn't necessarily schedule a frame immediately.
      for (
        var i = 0;
        i < 60 && find.byType(FacturaScreen).evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        await tester.pumpAndSettle();
      }
      expect(
        find.byType(FacturaScreen),
        findsOneWidget,
        reason: find
            .byType(SnackBar)
            .evaluate()
            .map((e) => (e.widget as SnackBar).content)
            .join(),
      );
      expect(find.text('Ana Perfil'), findsOneWidget);
      expect(find.text('Chile'), findsOneWidget);
      final reservation = (await repo.reservations()).single;
      expect(reservation.cliente, 'Ana Perfil');
      expect(reservation.pais, 'Chile');
      expect(reservation.driverLicense!.category, 'A-I');
      // El historial conserva la foto aunque el vehículo salga del catálogo.
      expect(reservation.imagen, 'assets/autos/corolla.jpg');
      await (repo.database.update(repo.database.vehicles)
            ..where((v) => v.id.equals('car-corolla')))
          .write(const VehiclesCompanion(archived: Value(true)));
      expect(
        (await repo.reservations()).single.imagen,
        'assets/autos/corolla.jpg',
      );
      expect(
        (await repo.vehicles()).where((v) => v.id == 'car-corolla'),
        isEmpty,
      );
      expect((await repo.profile())!.phone, '987654321');
      await app.saveProfile(
        const RentalProfile(name: 'Nombre nuevo', country: 'Perú'),
      );
      final snapshot = (await repo.reservations()).single;
      expect(snapshot.cliente, 'Ana Perfil');
      expect(snapshot.pais, 'Chile');
      expect(tester.takeException(), isNull);
    },
  );
}

// Drift uses real asynchronous work; let it finish outside the fake timer zone.
void testRealWidgets(
  String description,
  Future<void> Function(WidgetTester) body,
) {
  testWidgets(description, (tester) async {
    await tester.runAsync(() => body(tester));
  });
}

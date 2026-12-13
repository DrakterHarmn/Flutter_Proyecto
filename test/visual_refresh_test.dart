import 'package:alquiler_vehiculos/state/app_controller.dart';

import 'dart:ui' as ui;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:drift/native.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/screens/auth_shell.dart';
import 'package:alquiler_vehiculos/screens/customer_profile_screen.dart';
import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/data/usuario.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/services/profile_photo.dart';
import 'package:alquiler_vehiculos/services/rental_profile_codec.dart';
import 'package:alquiler_vehiculos/theme/app_theme.dart';
import 'package:alquiler_vehiculos/widgets/bottom_nav.dart';

import 'drift_repository_test.dart' show TestCipher;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  setUpAll(() async {
    final loader = FontLoader('Lato')
      ..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Lato-Bold.ttf'));
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  test('la foto de perfil es un JPEG portátil de tamaño limitado; la copia conserva los demás datos del perfil', () async {
    final source = img.Image(width: 420, height: 300);
    img.fill(source, color: img.ColorRgb8(80, 140, 200));
    final data = await ProfilePhoto.prepare(
      Uint8List.fromList(img.encodePng(source)),
    );
    final decoded = img.decodeJpg(ProfilePhoto.bytes(data)!)!;
    expect(decoded.width, 256);
    expect(decoded.height, 256);
    expect(data.length, lessThan(ProfilePhoto.maxEncodedLength));
    expect(ProfilePhoto.bytes('https://invalid.test/picture'), isNull);
    await expectLater(
      ProfilePhoto.prepare(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
    final p = const RentalProfile(
      name: 'Ana',
      country: 'Perú',
      documentNumber: '12345678',
      phone: '987654321',
    ).copyWith(avatarData: data, name: 'Ana Pérez');
    final roundtrip = profileFromJson(profileToJson(p));
    validateProfile(roundtrip);
    expect(roundtrip.avatarData, data);
    expect(roundtrip.documentNumber, '12345678');
    expect(roundtrip.phone, '987654321');
    expect(roundtrip.copyWith(avatarData: '').avatarData, isEmpty);
  });
  testWidgets(
    'la navegación de cuatro pestañas marca la pestaña elegida con la píldora ámbar',
    (tester) async {
      for (final dark in [false, true]) {
        int selected = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            home: StatefulBuilder(
              builder: (context, update) => Scaffold(
                bottomNavigationBar: BottomNav(
                  selectedIndex: selected,
                  onSelected: (value) => update(() => selected = value),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mapa'));
        await tester.pumpAndSettle();
        expect(selected, 1);
        expect(find.text('Favoritos'), findsNothing);
        final pills = tester
            .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
            .map((w) => (w.decoration as BoxDecoration?)?.color)
            .where((c) => c == AppTheme.amber);
        expect(pills, hasLength(1));
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets('capturas del diseño adaptable y sin desbordes en pantalla', (
    tester,
  ) async {
    final repo = DriftRentalRepository(
      database: AppDatabase(NativeDatabase.memory()),
      ownerId: 'visual-demo',
      seedVerifiedFleet: true,
      cipher: TestCipher(),
      legacyLoader: () async => null,
    );
    final app = AppController(
      repository: repo,
      usuario: const Usuario(
        nombre: 'María Pérez',
        correo: 'maria@ejemplo.com',
      ),
    );
    await app.inicializar();
    await app.saveProfile(
      const RentalProfile(
        name: 'María Pérez',
        country: 'Perú',
        phone: '987654321',
      ),
    );
    final boundaryKey = GlobalKey();
    Future<void> capture(
      String name,
      Widget screen, {
      bool dark = false,
      Size size = const Size(390, 844),
      Future<void> Function()? interact,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        AppScope(
          controller: app,
          child: MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            home: RepaintBoundary(key: boundaryKey, child: screen),
          ),
        ),
      );
      await tester.runAsync(() async {
        final context = boundaryKey.currentContext!;
        await precacheImage(
          const AssetImage('assets/branding/login_keys.png'),
          context,
        );
        for (final vehicle in app.vehiculos) {
          if (vehicle.imagen.isNotEmpty) {
            await precacheImage(AssetImage(vehicle.imagen), context);
          }
        }
      });
      await tester.pumpAndSettle();
      if (interact != null) {
        await interact();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: name);
      await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final dir = Directory('tmp/visual_qa')..createSync(recursive: true);
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      await tester.pumpWidget(const SizedBox());
    }

    try {
      await capture('login-mobile', const LoginScreen());
      await capture(
        'login-desktop',
        const LoginScreen(),
        size: const Size(1280, 800),
      );
      await capture(
        'home-light',
        Scaffold(
          body: const CatalogoScreen(),
          bottomNavigationBar: BottomNav(selectedIndex: 0, onSelected: (_) {}),
        ),
      );
      await capture(
        'home-dark',
        Scaffold(
          body: const CatalogoScreen(),
          bottomNavigationBar: BottomNav(selectedIndex: 0, onSelected: (_) {}),
        ),
        dark: true,
      );
      await capture(
        'profile-light',
        Scaffold(
          body: PerfilScreen(onOpenHistory: () {}),
          bottomNavigationBar: BottomNav(selectedIndex: 3, onSelected: (_) {}),
        ),
      );
      await capture(
        'map-light',
        Scaffold(
          body: const CompanyMapScreen(),
          bottomNavigationBar: BottomNav(selectedIndex: 1, onSelected: (_) {}),
        ),
      );
      await capture(
        'map-selected',
        Scaffold(
          body: const CompanyMapScreen(),
          bottomNavigationBar: BottomNav(selectedIndex: 1, onSelected: (_) {}),
        ),
        interact: () => tester.tap(find.byType(ListTile).last),
      );
      await capture(
        'reservations-light',
        Scaffold(
          body: const ReservasScreen(),
          bottomNavigationBar: BottomNav(selectedIndex: 2, onSelected: (_) {}),
        ),
      );
      await capture('edit-profile', CustomerProfileScreen(controller: app));
      await capture(
        'checkout-light',
        ReservationCheckoutScreen(
          vehicle: app.vehiculos.first,
          initialRange: DateTimeRange(
            start: DateUtils.dateOnly(DateTime.now())
                .add(const Duration(days: 2)),
            end: DateUtils.dateOnly(DateTime.now())
                .add(const Duration(days: 5)),
          ),
        ),
        // Deja terminar la carga real de licencias y pagos.
        interact: () => tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)),
        ),
      );
      await capture(
        'detail-light',
        DetalleScreen(vehicle: app.vehiculos.first),
      );
    } finally {
      await tester.pumpWidget(const SizedBox());
      app.dispose();
      await repo.close();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });
}

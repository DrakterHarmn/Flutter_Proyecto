import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:alquiler_vehiculos/data/countries.dart';
import 'package:alquiler_vehiculos/data/usuario.dart';
import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/l10n/app_strings.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/widgets/country_picker_field.dart';
import 'package:alquiler_vehiculos/widgets/bottom_nav.dart';
import 'package:alquiler_vehiculos/theme/app_theme.dart';

import 'drift_repository_test.dart' show TestCipher;
import 'vehicle_detail_flow_test.dart' show testRealWidgets;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await AppStrings.load();
    await (FontLoader('Lato')
          ..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Lato-Bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  test(
    'los 249 países tienen tres nombres y se reconocen los nombres antiguos',
    () {
      expect(countryNames.length, 249);
      expect(
        countryNames.values.every(
          (names) =>
              ['es', 'en', 'pt'].every((l) => names[l]?.isNotEmpty == true),
        ),
        isTrue,
      );
      expect(countryCodeFor('Peru'), 'PE');
      expect(countryCodeFor('Perú'), 'PE');
      expect(countryCodeFor('Germany'), 'DE');
      expect(countryCodeFor('Alemanha'), 'DE');
    },
  );
  test('las traducciones sin conexión conservan nombres, montos y la versión de la aceptación', () {
    expect(AppStrings.translate('en', 'Hola, Dany'), 'Hello, Dany');
    expect(
      AppStrings.translate('pt', 'No se pudo guardar. Vuelve a intentarlo.'),
      'Não foi possível salvar. Tente novamente.',
    );
    expect(AppStrings.translate('en', 'US\$ 170 / día'), 'US\$ 170 / day');
    expect(AppStrings.translate('pt', 'Dany Daniel'), 'Dany Daniel');
    expect(
      AppStrings.translate('en', 'Indica tu país.'),
      'Select your country.',
    );
    expect(
      AppStrings.translate('en', 'Total base estimado · 4 día(s)'),
      'Estimated base total · 4 day(s)',
    );
  });
  testWidgets('el selector de país busca sin tildes y selecciona un país', (
    tester,
  ) async {
    String selected = '';
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Form(
            child: CountryPickerField(
              value: '',
              onSelected: (s) => selected = s,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open-country-picker')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('country-search')),
      'peru',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-PE')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('country-PE')));
    await tester.pumpAndSettle();
    expect(selected, 'Perú');
    expect(tester.takeException(), isNull);
  });
  testRealWidgets(
    'contraste del perfil, selección de idioma e idiomas mostrados',
    (tester) async {
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        ownerId: 'preferences-demo',
        seedVerifiedFleet: true,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final app = AppController(
        repository: repo,
        usuario: const Usuario(nombre: 'Mapa', correo: 'demo@example.com'),
      );
      await app.inicializar();
      await app.saveProfile(
        const RentalProfile(name: 'Mapa', country: 'Perú', phone: '987654321'),
      );
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      final boundary = GlobalKey();
      Future<void> mount(bool dark) async {
        await tester.pumpWidget(
          AnimatedBuilder(
            animation: app,
            builder: (context, _) => AppScope(
              controller: app,
              child: MaterialApp(
                locale: Locale(app.languageCode),
                supportedLocales: const [
                  Locale('es'),
                  Locale('en'),
                  Locale('pt'),
                ],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                theme: dark ? AppTheme.dark() : AppTheme.light(),
                home: RepaintBoundary(
                  key: boundary,
                  child: Scaffold(
                    body: PerfilScreen(onOpenHistory: () {}),
                    bottomNavigationBar: BottomNav(
                      selectedIndex: 3,
                      onSelected: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> shot(String name) async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await render.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final dir = Directory('tmp/preferences_qa')
          ..createSync(recursive: true);
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      }

      try {
        await mount(true);
        expect(find.text('Disponible'), findsNothing);
        final tile = tester.widget<ListTile>(
          find.ancestor(
            of: find.text('Datos personales'),
            matching: find.byType(ListTile),
          ),
        );
        expect((tile.leading as Icon).color, AppTheme.coral);
        await shot('profile-dark-es');
        await tester.ensureVisible(find.text('Idioma'));
        await tester.tap(find.text('Idioma'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('language-en')));
        for (var i = 0; i < 30 && app.languageCode != 'en'; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pumpAndSettle();
        }
        await tester.pumpAndSettle();
        expect(app.languageCode, 'en');
        expect(await repo.language(), 'en');
        expect(find.text('Dark mode'), findsOneWidget);
        expect(
          app.displayUser.nombre,
          'Mapa',
          reason: 'The customer name must not be translated',
        );
        await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
        await tester.pumpAndSettle();
        await shot('profile-dark-en');
        await app.changeLanguage('pt');
        await mount(false);
        await shot('profile-light-pt');
        expect(find.text('Dados pessoais'), findsOneWidget);
        expect((await repo.profile())!.name, 'Mapa');
        expect((await repo.profile())!.country, 'Perú');
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        app.dispose();
        await repo.close();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        AppStrings.locale.value = const Locale('es');
      }
    },
  );
  test(
    'la migración a la versión 7 conserva el perfil y usa español por defecto',
    () async {
      final dir = await Directory.systemTemp.createTemp('renta_language_');
      final file = File('${dir.path}/old.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        await db.customStatement(
          "INSERT INTO profiles (id,theme) VALUES ('ana','dark')",
        );
        await db.customStatement(
          'ALTER TABLE profiles DROP COLUMN language_code',
        );
        await db.customStatement('PRAGMA user_version = 7');
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        final profile = await db.select(db.profiles).getSingle();
        expect(profile.theme, 'dark');
        expect(profile.languageCode, 'es');
        expect(db.schemaVersion, 8);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
}

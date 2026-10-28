import 'package:flutter/material.dart';

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as ll;
import 'package:flutter_localizations/flutter_localizations.dart';

import 'theme/app_theme.dart';
import 'widgets/custom_appbar.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/vehiculo_card.dart';

import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_data.dart';
import 'firebase_options.dart';
import 'data/soporte_config.dart';
import 'data/usuario.dart';
import 'features/web/portal_webview_screen.dart';
import 'widgets/profile_support_widgets.dart';
import 'widgets/user_avatar.dart';
import 'widgets/payment_method_picker.dart';
import 'screens/driver_licenses_screen.dart';
import 'services/app_analytics.dart';
import 'widgets/analytics_screen.dart';
import 'widgets/reservation_review.dart';
import 'screens/auth_shell.dart';
import 'repositories/drift_rental_repository.dart';

import 'package:firebase_auth/firebase_auth.dart';

part 'widgets/vehicle_artwork.dart';
part 'screens/home_screen.dart';
part 'screens/detail_screen.dart';
part 'screens/perfil_screen.dart';
part 'screens/soporte_screen.dart';
part 'screens/centro_ayuda_screen.dart';
part 'state/app_scope.dart';
part 'screens/vehicles.dart';
part 'screens/location.dart';
part 'screens/reservations.dart';

const _initialLima = LatLng(-12.121, -77.03);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AuthShell());
}

class RentaApp extends StatefulWidget {
  const RentaApp({
    super.key,
    this.analytics,
    this.ownerId,
    this.usuario = usuarioPrueba,
  });
  final String? ownerId;
  final Usuario usuario;
  final AppAnalytics? analytics;
  @override
  State<RentaApp> createState() => _RentaAppState();
}

class _RentaAppState extends State<RentaApp> with WidgetsBindingObserver {
  late final AppController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AppController(
      analytics: widget.analytics,
      usuario: widget.usuario,
      signOut: widget.ownerId == null ? null : FirebaseAuth.instance.signOut,
      repository: widget.ownerId == null
          ? null
          : DriftRentalRepository(ownerId: widget.ownerId!),
    )..inicializar();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_controller.cargando) {
      _controller.refreshReservations();
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => AppScope(
      controller: _controller,
      child: MaterialApp(
        navigatorObservers: [_controller.analytics.routes],
        title: 'Renta Autos',
        locale: const Locale('es', 'PE'),
        supportedLocales: const [Locale('es', 'PE')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        themeMode: switch (_controller.themeMode) {
          'dark' => ThemeMode.dark,
          'light' => ThemeMode.light,
          _ => ThemeMode.system,
        },
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const AppGate(),
      ),
    ),
  );
}

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});
  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  bool _offlineNoticeDismissed = false;
  int _index = 0;
  int _historyRequest = 0;
  static const _titles = ['Inicio', 'Mapa', 'Reservas', 'Favoritos', 'Perfil'];
  static const _analyticsTabs = [
    AppScreen.home,
    AppScreen.map,
    AppScreen.reservations,
    AppScreen.favorites,
    AppScreen.profile,
  ];
  void _ir(int value, {bool history = false}) {
    setState(() {
      _index = value;
      if (history) _historyRequest++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pages = [
      const CatalogoScreen(),
      const CompanyMapScreen(),
      ReservasScreen(openHistoryRequest: _historyRequest),
      const FavoritosScreen(),
      PerfilScreen(onOpenHistory: () => _ir(2, history: true)),
    ];
    return AnalyticsScreen(
      analytics: app.analytics,
      screen: _analyticsTabs[_index],
      child: Scaffold(
        appBar: CustomAppBar(
          title: Text(
            _titles[_index],
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: UserAvatarButton(
                usuario: app.usuario,
                selected: _index == 4,
                onTap: () => _ir(4),
              ),
            ),
          ],
        ),
        drawer: Drawer(
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      UserAvatar(usuario: app.usuario, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              app.usuario.nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (app.usuario.correo.trim().isNotEmpty)
                              Text(
                                app.usuario.correo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                for (var i = 0; i < _titles.length; i++)
                  ListTile(
                    leading: Icon(
                      [
                        Icons.home_outlined,
                        Icons.map_outlined,
                        Icons.calendar_month_outlined,
                        Icons.favorite_border,
                        Icons.person_outline,
                      ][i],
                    ),
                    title: Text(_titles[i]),
                    selected: _index == i,
                    onTap: () {
                      Navigator.pop(context);
                      _ir(i);
                    },
                  ),
                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('Portal web'),
                  minTileHeight: 56,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const PortalWebViewScreen(),
                      ),
                    );
                  },
                ),
                const ListTile(
                  leading: Icon(Icons.storage_outlined),
                  title: Text(
                    'Datos guardados en este dispositivo',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: app.avisoBusqueda == null || _offlineNoticeDismissed
                  ? const SizedBox.shrink(key: ValueKey('connected'))
                  : _OfflineNotice(
                      key: const ValueKey('offline'),
                      message: app.error,
                      onRetry: () {
                        setState(() => _offlineNoticeDismissed = false);
                        final lat = app.latitude;
                        final lng = app.longitude;
                        if (lat != null && lng != null) {
                          app.searchCompanies(
                            lat: lat,
                            lng: lng,
                            kind: app.tipoBusqueda,
                          );
                        }
                      },
                      onDismiss: () =>
                          setState(() => _offlineNoticeDismissed = true),
                    ),
            ),
            Expanded(
              child: IndexedStack(index: _index, children: pages),
            ),
          ],
        ),
        bottomNavigationBar: BottomNav(
          selectedIndex: _index,
          onSelected: (value) => _ir(value),
        ),
      ),
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onDismiss,
  });
  final String? message;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.secondaryContainer.withValues(alpha: .72),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 7, 8, 7),
        child: Row(
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 19,
              color: colors.onSecondaryContainer,
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Text(
                'Datos guardados en este dispositivo',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11),
              ),
            ),
            Tooltip(
              message: message ?? 'La b\u00fasqueda de empresas necesita Internet. Tus datos guardados siguen disponibles.',
              child: TextButton(
                onPressed: onRetry,
                child: const Text('Revisar'),
              ),
            ),
            IconButton(
              tooltip: 'Cerrar aviso',
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

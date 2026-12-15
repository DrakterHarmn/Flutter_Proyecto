import 'l10n/app_strings.dart';

import 'package:flutter/material.dart';

import 'dart:async';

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
import 'models/driver_license.dart';
import 'models/payment_method.dart';
import 'data/soporte_config.dart';
import 'data/usuario.dart';
import 'features/web/portal_webview_screen.dart';
import 'widgets/profile_support_widgets.dart';
import 'widgets/user_avatar.dart';
import 'widgets/payment_method_picker.dart';
import 'screens/payment_accounts_screen.dart';
import 'screens/customer_profile_screen.dart';
import 'screens/company_catalog_screen.dart';
import 'screens/driver_licenses_screen.dart';
import 'services/app_analytics.dart';
import 'widgets/analytics_screen.dart';
import 'widgets/reservation_review.dart';
import 'screens/auth_shell.dart';
import 'repositories/drift_rental_repository.dart';
import 'repositories/cloud_rental_repository.dart';
import 'services/account_cloud_store.dart';
import 'services/company_fleet_store.dart';
import 'services/app_firebase.dart';
import 'services/receipt_pdf.dart';
import 'services/device_auth.dart';
import 'services/vehicle_inspection_store.dart';
import 'screens/vehicle_inspection_screen.dart';
import 'screens/pickup_route_screen.dart';
import 'chatbot/assistant_context.dart';
import 'chatbot/chat_sheet.dart';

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
part 'screens/checkout_screen.dart';

const _initialLima = LatLng(-12.121, -77.03);

const useFirebaseEmulators = AppFirebase.emulated;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStrings.load();
  await AppFirebase.initialize();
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
  DateTime _lastResumeSync = DateTime.now();
  @override
  void initState() {
    super.initState();
    _controller = AppController(
      analytics: widget.analytics,
      usuario: widget.usuario,
      ownerId: widget.ownerId ?? 'guest',
      signOut: widget.ownerId == null ? null : AppFirebase.auth.signOut,
      fleetStore: widget.ownerId == null ? null : FirestoreCompanyFleetStore(),
      repository: widget.ownerId == null
          ? null
          : CloudRentalRepository(
              local: DriftRentalRepository(
                ownerId: widget.ownerId!,
                seedVerifiedFleet: true,
              ),
              cloud: FirestoreAccountStore(widget.ownerId!),
            ),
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
      // En web "resumed" llega con cada cambio de foco: como máximo una
      // sincronización por minuto.
      final now = DateTime.now();
      if (now.difference(_lastResumeSync) < const Duration(minutes: 1)) return;
      _lastResumeSync = now;
      if (_controller.cloudEnabled) {
        unawaited(_controller.synchronizeAccount().catchError((Object _) {}));
      } else {
        _controller.refreshReservations();
      }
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
        locale: Locale(_controller.languageCode),
        supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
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
  static const _titles = ['Inicio', 'Mapa', 'Reservas', 'Perfil'];
  static const _analyticsTabs = [
    AppScreen.home,
    AppScreen.map,
    AppScreen.reservations,
    AppScreen.profile,
  ];
  void _ir(int value, {bool history = false}) {
    setState(() {
      _index = value;
      if (history) _historyRequest++;
    });
  }

  AppController? _app;
  String? _highlight;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.of(context);
    if (identical(app, _app)) return;
    _app?.reservationsRequest.removeListener(_onReservationsRequest);
    _app = app..reservationsRequest.addListener(_onReservationsRequest);
  }

  @override
  void dispose() {
    _app?.reservationsRequest.removeListener(_onReservationsRequest);
    super.dispose();
  }

  /// Al terminar una reserva se abre la pestaña Reservas (Próximas) con la
  /// solicitud nueva resaltada, en lugar de volver al detalle del vehículo.
  void _onReservationsRequest() {
    final request = _app?.reservationsRequest.value;
    if (request == null || !mounted) return;
    setState(() {
      _index = 2;
      _highlight = request.isEmpty ? null : request;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pages = [
      CatalogoScreen(onOpenMap: () => _ir(1)),
      const CompanyMapScreen(),
      ReservasScreen(
        openHistoryRequest: _historyRequest,
        highlightId: _highlight,
      ),
      PerfilScreen(onOpenHistory: () => _ir(2, history: true)),
    ];
    return AnalyticsScreen(
      analytics: app.analytics,
      screen: _analyticsTabs[_index],
      child: Scaffold(
        appBar: CustomAppBar(
          title: Text(
            tr(context, _index == 0 ? 'Renta Autos' : _titles[_index]),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: UserAvatarButton(
                usuario: app.displayUser,
                selected: _index == 3,
                onTap: () => _ir(3),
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
                      UserAvatar(usuario: app.displayUser, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(context, app.displayUser.nombre),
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
                        Icons.person_outline,
                      ][i],
                    ),
                    title: Text(tr(context, _titles[i])),
                    selected: _index == i,
                    onTap: () {
                      Navigator.pop(context);
                      _ir(i);
                    },
                  ),
                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(tr(context, 'Portal web')),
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
                ListTile(
                  leading: Icon(Icons.storage_outlined),
                  title: Text(
                    tr(context, 'Datos guardados en este dispositivo'),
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
              // Solo si la búsqueda falló y no hay nada que mostrar.
              child:
                  app.avisoBusqueda == null ||
                      app.empresas.isNotEmpty ||
                      _offlineNoticeDismissed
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
              child: IndexedStack(
                index: _index,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    HeroMode(enabled: i == _index, child: pages[i]),
                ],
              ),
            ),
          ],
        ),
        // Renta Bot: en Inicio y Reservas (el Mapa ya tiene sus controles).
        floatingActionButton: _index == 0 || _index == 2
            ? FloatingActionButton(
                heroTag: 'renta-bot',
                tooltip: tr(context, 'Asistente Renta Bot'),
                onPressed: () => _openAssistant(context, app),
                child: const Icon(Icons.smart_toy_outlined),
              )
            : null,
        bottomNavigationBar: BottomNav(
          selectedIndex: _index,
          onSelected: (value) => _ir(value),
        ),
      ),
    );
  }
}

void _openAssistant(BuildContext context, AppController app) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => ChatSheet(
      vehicles: app.vehiculos,
      // Se recalcula en cada mensaje: catálogo y reservas siempre al día.
      systemPrompt: () => AssistantContext(
        vehicles: app.vehiculos,
        reservations: app.reservas,
      ).build(),
      onOpenVehicle: (vehicle) {
        Navigator.pop(sheetContext);
        Navigator.push(
          context,
          premiumPageRoute(DetalleScreen(vehicle: vehicle)),
        );
      },
    ),
  );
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
            Expanded(
              child: Text(
                tr(context, 'Datos guardados en este dispositivo'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11),
              ),
            ),
            Tooltip(
              message: message ?? 'La b\u00fasqueda de empresas necesita Internet. Tus datos guardados siguen disponibles.',
              child: TextButton(
                onPressed: onRetry,
                child: Text(tr(context, 'Revisar')),
              ),
            ),
            IconButton(
              tooltip: tr(context, 'Cerrar aviso'),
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

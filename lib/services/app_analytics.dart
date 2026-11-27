import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/widgets.dart';

/// Only fixed screen names and explicitly selected, non-personal parameters.
enum AppScreen {
  home('Inicio'),
  map('Mapa'),
  reservations('Reservas'),
  favorites('Favoritos'),
  profile('Perfil'),
  vehicleDetail('Detalle de vehiculo'),
  pickup('Empresa de recojo'),
  checkout('Tu reserva'),
  receipt('Comprobante'),
  licenses('Mis licencias'),
  licenseEditor('Editar licencia'),
  support('Soporte'),
  help('Centro de ayuda');

  const AppScreen(this.label);
  final String label;
}

abstract interface class AnalyticsSink {
  Future<void> screen(AppScreen screen);
  Future<void> event(String name, Map<String, Object> parameters);
}

class FirebaseAnalyticsSink implements AnalyticsSink {
  FirebaseAnalyticsSink(this.analytics, {this.debugMode = false});
  final FirebaseAnalytics analytics;
  final bool debugMode;
  Map<String, Object> _parameters(Map<String, Object> values) => {
    ...values,
    if (debugMode) 'debug_mode': 1,
  };
  @override
  Future<void> screen(AppScreen screen) => analytics.logScreenView(
    screenName: screen.label,
    screenClass: 'Flutter',
    parameters: _parameters({}),
  );
  @override
  Future<void> event(String name, Map<String, Object> parameters) =>
      analytics.logEvent(name: name, parameters: _parameters(parameters));
}

class AppAnalytics {
  AppAnalytics({this.sink});
  factory AppAnalytics.firebase() => AppAnalytics(
    sink: FirebaseAnalyticsSink(
      FirebaseAnalytics.instance,
      debugMode: const bool.fromEnvironment('ANALYTICS_DEBUG'),
    ),
  );
  final AnalyticsSink? sink;
  final routes = RouteObserver<PageRoute<dynamic>>();
  AppScreen? _lastScreen;
  Future<void> _send(Future<void> Function(AnalyticsSink) operation) async {
    final target = sink;
    if (target == null) return;
    try {
      await operation(target);
    } catch (_) {
      // Statistics must never block navigation or change the result of a saved request.
    }
  }

  Future<void> screen(AppScreen screen) async {
    if (_lastScreen == screen) return;
    _lastScreen = screen;
    await _send((sink) => sink.screen(screen));
  }

  Future<void> vehicleViewed(String id, String kind) => _send(
    (sink) =>
        sink.event('vehicle_view', {'vehicle_id': id, 'vehicle_type': kind}),
  );
  Future<void> favoriteChanged(String id, bool added) => _send(
    (sink) => sink.event(added ? 'favorite_added' : 'favorite_removed', {
      'vehicle_id': id,
    }),
  );
  Future<void> reservationSaved(String kind, int days) => _send(
    (sink) => sink.event('reservation_request_saved', {
      'vehicle_type': kind,
      'rental_days': days,
    }),
  );
  Future<void> reservationCancelled() =>
      _send((sink) => sink.event('reservation_request_cancelled', {}));
  Future<void> companySearchCompleted(String kind, int radius, int count) =>
      _send(
        (sink) => sink.event('company_search_completed', {
          'vehicle_type': kind,
          'radius_km': radius ~/ 1000,
          'result_count': count,
        }),
      );
}

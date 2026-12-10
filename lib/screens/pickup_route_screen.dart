import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';
import '../services/device_battery.dart';

/// Sigue la posición del cliente en vivo mientras va a recoger el vehículo.
/// Usa `getPositionStream`, que por dentro es un EventChannel: llega un dato
/// cada vez que el teléfono se mueve.
class PickupRouteScreen extends StatefulWidget {
  const PickupRouteScreen({
    super.key,
    required this.companyName,
    this.companyAddress,
    this.companyLocation,
  });

  final String companyName;
  final String? companyAddress;
  final LatLng? companyLocation;

  @override
  State<PickupRouteScreen> createState() => _PickupRouteScreenState();
}

class _PickupRouteScreenState extends State<PickupRouteScreen> {
  static const _lowBattery = 20;

  final MapController _map = MapController();
  StreamSubscription<Position>? _subscription;
  LatLng? _position;
  int _updates = 0;
  bool _follow = true;
  String? _status;
  int? _battery;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    // Sin esto el GPS seguiría encendido al salir de la pantalla.
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final battery = await DeviceBattery.level();
    if (mounted) setState(() => _battery = battery);

    if (!await Geolocator.isLocationServiceEnabled()) {
      if (mounted) {
        setState(() => _status = 'Activa la ubicación (GPS) del teléfono.');
      }
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(
          () => _status = permission == LocationPermission.deniedForever
              ? 'El permiso de ubicación está bloqueado. Habilítalo en Ajustes.'
              : 'Sin permiso de ubicación no se puede seguir tu recorrido.',
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() => _status = null);
    _subscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5, // metros
          ),
        ).listen(
          (position) {
            if (!mounted) return;
            final next = LatLng(position.latitude, position.longitude);
            setState(() {
              _position = next;
              _updates++;
            });
            if (_follow) _map.move(next, _map.camera.zoom);
          },
          onError: (Object error) {
            if (mounted) {
              setState(() => _status = 'Se perdió la señal de ubicación.');
            }
          },
        );
  }

  double? get _distanceMeters {
    final me = _position, target = widget.companyLocation;
    if (me == null || target == null) return null;
    return Geolocator.distanceBetween(
      me.latitude,
      me.longitude,
      target.latitude,
      target.longitude,
    );
  }

  String _formatDistance(double meters) => meters >= 1000
      ? '${(meters / 1000).toStringAsFixed(1)} km'
      : '${meters.round()} m';

  Future<void> _openNavigation() {
    final target = widget.companyLocation;
    final destination = target != null
        ? '${target.latitude},${target.longitude}'
        : [
            widget.companyName,
            widget.companyAddress,
          ].whereType<String>().join(' ');
    return launchUrl(
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': destination,
      }),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final distance = _distanceMeters;
    final center =
        _position ?? widget.companyLocation ?? const LatLng(-12.046, -77.043);
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Cómo llegar'))),
      body: Column(
        children: [
          if (_battery != null && _battery! < _lowBattery)
            MaterialBanner(
              leading: const Icon(Icons.battery_alert_rounded),
              content: Text(
                tr(
                  context,
                  'Batería baja ($_battery %). El seguimiento con GPS consume energía.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _battery = null),
                  child: Text(tr(context, 'Entendido')),
                ),
              ],
            ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 15,
                    onPositionChanged: (_, hasGesture) {
                      if (hasGesture && _follow) {
                        setState(() => _follow = false);
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.alquiler_vehiculos',
                    ),
                    if (_position != null && widget.companyLocation != null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [_position!, widget.companyLocation!],
                            strokeWidth: 3,
                            color: scheme.primary.withValues(alpha: .6),
                            pattern: StrokePattern.dashed(segments: [10, 8]),
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        if (widget.companyLocation != null)
                          Marker(
                            point: widget.companyLocation!,
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.storefront_rounded,
                              size: 36,
                              color: scheme.error,
                            ),
                          ),
                        if (_position != null)
                          Marker(
                            point: _position!,
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.my_location_rounded,
                              size: 32,
                              color: scheme.primary,
                            ),
                          ),
                      ],
                    ),
                    const SimpleAttributionWidget(
                      source: Text('OpenStreetMap contributors'),
                    ),
                  ],
                ),
                if (!_follow && _position != null)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: FloatingActionButton.small(
                      tooltip: tr(context, 'Seguir mi posición'),
                      onPressed: () {
                        setState(() => _follow = true);
                        _map.move(_position!, _map.camera.zoom);
                      },
                      child: const Icon(Icons.gps_fixed),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr(context, widget.companyName),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.companyAddress?.isNotEmpty == true)
                    Text(
                      tr(context, widget.companyAddress!),
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      context,
                      _status ??
                          (_position == null
                              ? 'Buscando tu ubicación...'
                              : distance != null
                              ? 'Estás a ${_formatDistance(distance)} en línea recta · $_updates actualizaciones'
                              : 'Siguiendo tu ubicación · $_updates actualizaciones'),
                    ),
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _openNavigation,
                    icon: const Icon(Icons.directions_rounded),
                    label: Text(tr(context, 'Abrir navegación')),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

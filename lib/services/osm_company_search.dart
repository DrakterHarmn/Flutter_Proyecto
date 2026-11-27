import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;

import '../models/rental_company.dart';

class OsmCompanySearch {
  OsmCompanySearch({
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 15),
    this.snapshotLoader,
  }) : _client = client ?? http.Client();
  final http.Client _client;
  final Duration requestTimeout;

  /// Lee una copia local de OpenStreetMap (assets/data/osm_snapshot.json,
  /// generada con tool/build_osm_snapshot.py). Dentro de sus zonas la búsqueda
  /// es instantánea y no depende de servidores públicos saturados.
  final Future<String> Function()? snapshotLoader;
  Future<Map<String, dynamic>?>? _snapshot;

  /// Copia incluida con la app.
  static Future<String> bundledSnapshot() =>
      rootBundle.loadString('assets/data/osm_snapshot.json');

  Future<List<dynamic>?> _snapshotElements(
    double latitude,
    double longitude,
    String kind,
  ) async {
    final loader = snapshotLoader;
    if (loader == null) return null;
    final snapshot = await (_snapshot ??= loader()
        .then((raw) => jsonDecode(raw) as Map<String, dynamic>?)
        .catchError((Object _) => null));
    if (snapshot == null) return null;
    final covered = (snapshot['areas'] as List? ?? const []).any((raw) {
      final area = raw as Map<String, dynamic>;
      return _distanceMeters(
            latitude,
            longitude,
            (area['lat'] as num).toDouble(),
            (area['lng'] as num).toDouble(),
          ) <=
          (area['radius'] as num).toDouble();
    });
    return covered ? snapshot[kind] as List<dynamic>? : null;
  }

  Future<List<RentalCompany>> search({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  }) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180 ||
        radiusMeters <= 0 ||
        (kind != 'car' && kind != 'motorcycle')) {
      throw const OsmSearchException(
        'Elige una ubicación y un tipo de vehículo válidos.',
      );
    }
    // Restrict the server scan to a small bounding box before tag matching.
    // Filter the returned points by exact distance below.
    final latDelta = radiusMeters / 111195.0;
    final cosLat = math.cos(latitude * math.pi / 180).abs();
    final lngDelta = radiusMeters / (111195.0 * math.max(cosLat, .001));
    final west = longitude - lngDelta;
    final east = longitude + lngDelta;
    final south = math.max(-90.0, latitude - latDelta);
    final north = math.min(90.0, latitude + latDelta);
    final area = west >= -180 && east <= 180 && cosLat > .001
        ? '($south,$west,$north,$east)'
        : '(around:$radiusMeters,$latitude,$longitude)';
    final tags = kind == 'car'
        ? [
            '["amenity"="car_rental"]',
            '["shop"="car"]',
            '["rental"~"(^|;)car(;|\$)",i]',
            '["car:rental"]["car:rental"!="no"]',
          ]
        : [
            '["amenity"="motorcycle_rental"]',
            '["shop"="motorcycle"]',
            '["rental"~"(^|;)(motorcycle|moped)(;|\$)",i]',
            '["motorcycle:rental"]["motorcycle:rental"!="no"]',
          ];
    final query =
        '[out:json][timeout:15];(${tags.map((tag) => 'nwr$area$tag;').join()});out center tags;';
    final elements =
        await _snapshotElements(latitude, longitude, kind) ??
        (await _fetch(query))['elements'] as List<dynamic>? ??
        const [];
    final companies = <RentalCompany>[];
    final seen = <String>{};
    for (final raw in elements) {
      final element = raw as Map<String, dynamic>;
      final type = element['type'] as String?;
      final id = element['id'] as int?;
      if (type == null || id == null) continue;
      final osmId = '$type/$id';
      if (!seen.add(osmId)) continue;
      final tags = (element['tags'] as Map<String, dynamic>?) ?? const {};
      final point = (element['center'] as Map<String, dynamic>?) ?? element;
      final placeLat = (point['lat'] as num?)?.toDouble();
      final placeLng = (point['lon'] as num?)?.toDouble();
      if (placeLat == null || placeLng == null) continue;
      if (_distanceMeters(latitude, longitude, placeLat, placeLng) >
          radiusMeters) {
        continue;
      }
      final name =
          (tags['name'] ?? tags['operator'] ?? tags['brand']) as String?;
      if (name == null || name.trim().isEmpty) continue;
      final street = [
        tags['addr:street'],
        tags['addr:housenumber'],
      ].whereType<String>().where((value) => value.isNotEmpty).join(' ');
      final address =
          (tags['addr:full'] as String?) ??
          [
            street,
            tags['addr:suburb'],
            tags['addr:city'],
          ].whereType<String>().where((value) => value.isNotEmpty).join(', ');
      companies.add(
        RentalCompany(
          id: osmId,
          name: name.trim(),
          address: address.isNotEmpty
              ? address
              : 'Dirección no registrada en OpenStreetMap',
          latitude: placeLat,
          longitude: placeLng,
          distanceMeters: _distanceMeters(
            latitude,
            longitude,
            placeLat,
            placeLng,
          ),
          primaryType: _category(tags, kind),
        ),
      );
    }
    companies.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return companies;
  }

  String _category(Map<String, dynamic> tags, String kind) {
    final sale = tags['shop'] == (kind == 'car' ? 'car' : 'motorcycle');
    final rental =
        tags['amenity'] == '${kind}_rental' ||
        RegExp(
          kind == 'car' ? r'(^|;)car(;|$)' : r'(^|;)(motorcycle|moped)(;|$)',
          caseSensitive: false,
        ).hasMatch((tags['rental'] ?? '').toString()) ||
        (tags['$kind:rental'] != null &&
            ![
              'no',
              'false',
              '0',
              '',
            ].contains(tags['$kind:rental'].toString().toLowerCase()));
    return '${kind}_${sale
        ? rental
              ? 'sales_and_rental'
              : 'sales'
        : 'rental'}';
  }

  // Instancias públicas de wiki.openstreetmap.org/wiki/Overpass_API.
  // overpass-api.de suele responder 502 "at capacity" en segundos; maps.mail.ru
  // permite CORS (sirve en web) y responde aunque el principal esté saturado.
  // Se prueban en orden, una a la vez; sin consultas en segundo plano.
  static final endpoints = [
    Uri.https('overpass-api.de', '/api/interpreter'),
    Uri.https('maps.mail.ru', '/osm/tools/overpass/api/interpreter'),
    Uri.https('overpass.private.coffee', '/api/interpreter'),
  ];

  Future<Map<String, dynamic>> _fetch(String query) async {
    var message =
        'El servicio de locales no está disponible. Inténtalo nuevamente.';
    for (final endpoint in endpoints) {
      final abort = Completer<void>();
      try {
        final request =
            http.AbortableRequest('POST', endpoint, abortTrigger: abort.future)
              ..headers.addAll({
                'content-type':
                    'application/x-www-form-urlencoded; charset=utf-8',
                'accept': 'application/json',
                if (!kIsWeb) 'user-agent': 'RentaAutosDemo/1.0',
              })
              ..body = 'data=${Uri.encodeQueryComponent(query)}';
        // Bound both the connection and the response body. Actually abort fetch
        // on timeout so a hidden request does not keep running in the browser.
        final response =
            await (() async => http.Response.fromStream(
              await _client.send(request),
            ))().timeout(
              requestTimeout,
              onTimeout: () {
                abort.complete();
                throw TimeoutException('Company search timed out');
              },
            );
        if (response.statusCode == 429) {
          // Respect rate limiting; the user can retry later.
          throw const OsmSearchException(
            'El servicio de locales está ocupado. Espera un momento y vuelve a buscar.',
          );
        }
        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic> &&
              decoded['elements'] is List &&
              decoded['remark'] == null) {
            return decoded;
          }
          message = 'El servicio no pudo completar la búsqueda. Prueba un radio menor.';
        } else {
          message =
              'El servicio de locales respondió con error ${response.statusCode}. Inténtalo nuevamente.';
          if (response.statusCode == 400) throw OsmSearchException(message);
        }
      } on TimeoutException {
        message = 'El servicio de locales tardó demasiado. Vuelve a buscar o reduce el radio.';
      } on http.ClientException {
        message = 'No se pudo conectar al servicio de locales. Revisa Wi-Fi o datos móviles y vuelve a buscar.';
      } on FormatException {
        message = 'El servicio de locales envió una respuesta inválida. Inténtalo nuevamente.';
      }
    }
    throw OsmSearchException(message);
  }

  void close() => _client.close();

  double _distanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLon = (lon2 - lon1) * math.pi / 180;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}

class OsmSearchException implements Exception {
  const OsmSearchException(this.message);
  final String message;
  @override
  String toString() => message;
}

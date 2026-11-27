import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

import '../models/rental_company.dart';

class OsmCompanySearch {
  OsmCompanySearch({
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 8),
  }) : _client = client ?? http.Client();
  final http.Client _client;
  final Duration requestTimeout;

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
            '["rental"~"(^|;)car(;|\$)",i]',
            '["car:rental"]["car:rental"!="no"]',
          ]
        : [
            '["amenity"="motorcycle_rental"]',
            '["rental"~"(^|;)(motorcycle|moped)(;|\$)",i]',
            '["motorcycle:rental"]["motorcycle:rental"!="no"]',
          ];
    final query =
        '[out:json][timeout:6];(${tags.map((tag) => 'nwr$area$tag;').join()});out center tags;';
    final decoded = await _fetch(query);
    final elements = decoded['elements'] as List<dynamic>? ?? const [];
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
          primaryType: (tags['amenity'] ?? tags['rental'] ?? '').toString(),
        ),
      );
    }
    companies.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return companies;
  }

  // Public instances listed at wiki.openstreetmap.org/wiki/Overpass_API.
  // At most one sequential fallback per search; no background polling.
  Future<Map<String, dynamic>> _fetch(String query) async {
    var message =
        'El servicio de locales no está disponible. Inténtalo nuevamente.';
    for (final host in ['overpass-api.de', 'overpass.private.coffee']) {
      final abort = Completer<void>();
      try {
        final request =
            http.AbortableRequest(
                'POST',
                Uri.https(host, '/api/interpreter'),
                abortTrigger: abort.future,
              )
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

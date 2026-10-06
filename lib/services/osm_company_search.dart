import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../models/rental_company.dart';

class OsmCompanySearch {
  OsmCompanySearch({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<List<RentalCompany>> search({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  }) async {
    final query = kind == 'car'
        ? '[out:json][timeout:18];(nwr(around:$radiusMeters,$latitude,$longitude)["amenity"="car_rental"];nwr(around:$radiusMeters,$latitude,$longitude)["rental"~"(^|;)car(;|\$)",i];);out center tags;'
        : '[out:json][timeout:18];(nwr(around:$radiusMeters,$latitude,$longitude)["amenity"="motorcycle_rental"];nwr(around:$radiusMeters,$latitude,$longitude)["rental"~"(^|;)(motorcycle|moped)(;|\$)",i];);out center tags;';
    final response = await _client
        .post(
          Uri.https('overpass-api.de', '/api/interpreter'),
          headers: const {
            'content-type': 'application/x-www-form-urlencoded; charset=utf-8',
            'user-agent': 'RentaAutosDemo/1.0',
          },
          body: 'data=${Uri.encodeQueryComponent(query)}',
        )
        .timeout(const Duration(seconds: 24));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OsmSearchException(
        response.statusCode == 429
            ? 'La búsqueda de OpenStreetMap está ocupada. Inténtalo en un momento.'
            : 'No se pudo actualizar la búsqueda de locales. Inténtalo de nuevo.',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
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

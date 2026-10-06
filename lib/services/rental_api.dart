import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/rental_company.dart';
import '../models/solicitud_reserva.dart';
import '../models/vehiculo.dart';

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  // USB default when adb reverse is enabled. Use run_phone.cmd for
  // automatic USB/Wi-Fi address detection.
  defaultValue: 'http://127.0.0.1:8787',
);

class RentalApi {
  RentalApi({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? Uri.parse(apiBaseUrl);
  final http.Client _client;
  final Uri _baseUri;

  Uri _uri(String path, [Map<String, String>? query]) =>
      _baseUri.replace(path: path, queryParameters: query);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final uri = _uri(path, query);
    late final http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client.get(uri).timeout(const Duration(seconds: 6));
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: {'content-type': 'application/json'},
                body: jsonEncode(body),
              )
              .timeout(const Duration(seconds: 6));
        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: {'content-type': 'application/json'},
                body: jsonEncode(body),
              )
              .timeout(const Duration(seconds: 6));
        case 'DELETE':
          response = await _client
              .delete(uri)
              .timeout(const Duration(seconds: 6));
        default:
          throw StateError('Unsupported request');
      }
    } on Exception catch (error) {
      throw ApiException('Cannot reach the PC service at $_baseUri. $error');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        decoded['error'] as String? ?? 'Server error ${response.statusCode}.',
      );
    }
    return decoded;
  }

  Future<bool> checkHealth() async =>
      (await _request('GET', '/health'))['ok'] == true;
  Future<List<Vehiculo>> vehicles() async =>
      ((await _request('GET', '/api/vehicles'))['vehicles'] as List<dynamic>)
          .map((item) => Vehiculo.fromJson(item as Map<String, dynamic>))
          .toList();
  Future<Set<String>> favorites() async =>
      ((await _request('GET', '/api/favorites'))['ids'] as List<dynamic>)
          .cast<String>()
          .toSet();
  Future<Set<String>> setFavorite(String id, bool favorite) async {
    final result = favorite
        ? await _request('PUT', '/api/favorites', body: {'vehicleId': id})
        : await _request('DELETE', '/api/favorites/${Uri.encodeComponent(id)}');
    return (result['ids'] as List<dynamic>).cast<String>().toSet();
  }

  Future<List<SolicitudReserva>> reservations({String status = 'all'}) async =>
      ((await _request(
                'GET',
                '/api/reservations',
                query: {'status': status},
              ))['reservations']
              as List<dynamic>)
          .map(
            (item) => SolicitudReserva.fromJson(item as Map<String, dynamic>),
          )
          .toList();
  Future<SolicitudReserva> createReservation({
    required Vehiculo vehicle,
    required DateTime start,
    required DateTime end,
    required RentalCompany company,
    required String customerName,
    required String country,
  }) async {
    final json = await _request(
      'POST',
      '/api/reservations',
      body: {
        'vehicleId': vehicle.id,
        'customerName': customerName.trim(),
        'country': country,
        'start': DateTime(start.year, start.month, start.day).toIso8601String(),
        'end': DateTime(end.year, end.month, end.day).toIso8601String(),
        'companyId': company.id,
        'companyName': company.name,
        'companyAddress': company.address,
        'companyLat': company.latitude,
        'companyLng': company.longitude,
      },
    );
    return SolicitudReserva.fromJson(
      json['reservation'] as Map<String, dynamic>,
    );
  }

  Future<SolicitudReserva> cancelReservation(String id) async {
    final json = await _request('POST', '/api/reservations/$id/cancel');
    return SolicitudReserva.fromJson(
      json['reservation'] as Map<String, dynamic>,
    );
  }

  Future<String> theme() async =>
      (await _request('GET', '/api/settings'))['theme'] as String? ?? 'system';
  Future<String> setTheme(String theme) async =>
      (await _request('PUT', '/api/settings', body: {'theme': theme}))['theme']
          as String;
  Future<List<RentalCompany>> nearbyCompanies({
    required double latitude,
    required double longitude,
    required String kind,
    int radiusMeters = 8000,
  }) async =>
      ((await _request(
                'GET',
                '/api/companies/nearby',
                query: {
                  'lat': '$latitude',
                  'lng': '$longitude',
                  'kind': kind,
                  'radius': '$radiusMeters',
                },
              ))['companies']
              as List<dynamic>)
          .map((item) => RentalCompany.fromJson(item as Map<String, dynamic>))
          .toList();
  void dispose() => _client.close();
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

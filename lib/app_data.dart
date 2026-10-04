import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  // Default for the current physical-phone demo network. Override with
  // --dart-define=API_BASE_URL=... when the PC's LAN address changes.
  defaultValue: 'http://192.168.1.9:8787',
);

@immutable
class Vehiculo {
  const Vehiculo({
    required this.id,
    required this.nombre,
    required this.marca,
    required this.categoria,
    required this.tipo,
    required this.precioDiario,
    required this.imagen,
    required this.transmision,
    required this.asientos,
    required this.combustible,
  });
  final String id,
      nombre,
      marca,
      categoria,
      tipo,
      imagen,
      transmision,
      combustible;
  final double precioDiario;
  final int asientos;

  factory Vehiculo.fromJson(Map<String, dynamic> json) => Vehiculo(
    id: json['id'] as String,
    nombre: json['name'] as String,
    marca: json['brand'] as String,
    categoria: json['category'] as String,
    tipo: json['kind'] as String,
    precioDiario: (json['dailyRate'] as num).toDouble(),
    imagen: json['image'] as String? ?? '',
    transmision: json['transmission'] as String,
    asientos: json['seats'] as int,
    combustible: json['fuel'] as String,
  );
}

@immutable
class RentalCompany {
  const RentalCompany({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    required this.primaryType,
  });
  final String id, name, address, primaryType;
  final double latitude, longitude, distanceMeters;

  factory RentalCompany.fromJson(Map<String, dynamic> json) => RentalCompany(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String? ?? '',
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    distanceMeters: (json['distanceMeters'] as num?)?.toDouble() ?? 0,
    primaryType: json['primaryType'] as String? ?? '',
  );
}

@immutable
class SolicitudReserva {
  const SolicitudReserva({
    required this.id,
    required this.vehiculoId,
    required this.vehiculoNombre,
    required this.tipo,
    required this.inicio,
    required this.fin,
    required this.dias,
    required this.tarifaDiaria,
    required this.total,
    required this.lugarId,
    required this.empresaNombre,
    required this.empresaDireccion,
    required this.estado,
  });
  final String id, vehiculoId, vehiculoNombre, tipo, lugarId, estado;
  final String? empresaNombre, empresaDireccion;
  final DateTime inicio, fin;
  final int dias;
  final double tarifaDiaria, total;

  factory SolicitudReserva.fromJson(Map<String, dynamic> json) =>
      SolicitudReserva(
        id: json['id'] as String,
        vehiculoId: json['vehicleId'] as String,
        vehiculoNombre: json['vehicleName'] as String,
        tipo: json['kind'] as String,
        inicio: DateTime.parse(json['start'] as String),
        fin: DateTime.parse(json['end'] as String),
        dias: json['days'] as int,
        tarifaDiaria: (json['dailyRate'] as num).toDouble(),
        total: (json['estimate'] as num).toDouble(),
        lugarId:
            json['companyId'] as String? ?? json['placeId'] as String? ?? '',
        empresaNombre: json['companyName'] as String?,
        empresaDireccion: json['companyAddress'] as String?,
        estado: json['status'] as String,
      );
}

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
          response = await _client
              .get(uri)
              .timeout(const Duration(seconds: 18));
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: {'content-type': 'application/json'},
                body: jsonEncode(body),
              )
              .timeout(const Duration(seconds: 18));
        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: {'content-type': 'application/json'},
                body: jsonEncode(body),
              )
              .timeout(const Duration(seconds: 18));
        case 'DELETE':
          response = await _client
              .delete(uri)
              .timeout(const Duration(seconds: 18));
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
  }) async {
    final json = await _request(
      'POST',
      '/api/reservations',
      body: {
        'vehicleId': vehicle.id,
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

class AppController extends ChangeNotifier {
  AppController({RentalApi? api}) : _api = api ?? RentalApi();
  final RentalApi _api;
  List<Vehiculo> vehiculos = const [];
  List<SolicitudReserva> reservas = const [];
  Set<String> favoritos = <String>{};
  List<RentalCompany> empresas = const [];
  RentalCompany? empresaSeleccionada;
  String tipoBusqueda = 'car';
  String themeMode = 'system';
  String? error;
  bool cargando = true, buscandoEmpresas = false;
  double? latitude, longitude;

  static const marcas = <String>[
    'Popular',
    'Toyota',
    'Jeep',
    'Tesla',
    'Ford',
    'Hyundai',
    'Infiniti',
    'Dacia',
    'Motos',
  ];
  List<Vehiculo> filtrar({String marca = 'Popular', String query = ''}) =>
      vehiculos.where((vehicle) {
        final categoryMatch =
            marca == 'Popular' ||
            (marca == 'Motos'
                ? vehicle.tipo == 'motorcycle'
                : vehicle.marca == marca);
        final text = query.trim().toLowerCase();
        final textMatch =
            text.isEmpty ||
            '${vehicle.nombre} ${vehicle.marca} ${vehicle.categoria}'
                .toLowerCase()
                .contains(text);
        return categoryMatch && textMatch;
      }).toList();
  List<Vehiculo> get vehiculosFavoritos =>
      vehiculos.where((v) => favoritos.contains(v.id)).toList();

  Future<void> inicializar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final result = await Future.wait<Object>([
        _api.vehicles(),
        _api.favorites(),
        _api.reservations(),
        _api.theme(),
      ]);
      vehiculos = result[0] as List<Vehiculo>;
      favoritos = result[1] as Set<String>;
      reservas = result[2] as List<SolicitudReserva>;
      themeMode = result[3] as String;
    } catch (exception) {
      error = exception.toString();
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> alternarFavorito(String id) async {
    try {
      favoritos = await _api.setFavorite(id, !favoritos.contains(id));
      error = null;
    } catch (exception) {
      error = exception.toString();
    }
    notifyListeners();
  }

  Future<void> refreshReservations() async {
    try {
      reservas = await _api.reservations();
      error = null;
    } catch (exception) {
      error = exception.toString();
    }
    notifyListeners();
  }

  Future<void> createReservation({
    required Vehiculo vehicle,
    required DateTime start,
    required DateTime end,
    required RentalCompany company,
  }) async {
    final saved = await _api.createReservation(
      vehicle: vehicle,
      start: start,
      end: end,
      company: company,
    );
    reservas = [saved, ...reservas.where((item) => item.id != saved.id)];
    notifyListeners();
  }

  Future<void> cancelReservation(String id) async {
    final changed = await _api.cancelReservation(id);
    reservas = reservas.map((item) => item.id == id ? changed : item).toList();
    notifyListeners();
  }

  Future<void> changeTheme(String value) async {
    themeMode = await _api.setTheme(value);
    notifyListeners();
  }

  Future<List<RentalCompany>> searchCompanies({
    required double lat,
    required double lng,
    required String kind,
    int radius = 8000,
  }) async {
    latitude = lat;
    longitude = lng;
    tipoBusqueda = kind;
    buscandoEmpresas = true;
    error = null;
    notifyListeners();
    try {
      empresas = await _api.nearbyCompanies(
        latitude: lat,
        longitude: lng,
        kind: kind,
        radiusMeters: radius,
      );
    } catch (exception) {
      error = exception.toString();
      empresas = const [];
    } finally {
      buscandoEmpresas = false;
      notifyListeners();
    }
    return empresas;
  }

  void selectCompany(RentalCompany company) {
    empresaSeleccionada = company;
    notifyListeners();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}

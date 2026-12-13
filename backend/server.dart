import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

final _port =
    int.tryParse(Platform.environment['RENTAL_API_PORT'] ?? '8787') ?? 8787;
final _bindHost = Platform.environment['RENTAL_BIND_HOST'] ?? '0.0.0.0';
final _nearbyCache = <String, _NearbyCacheEntry>{};
const _storeFile = 'backend/data/renta_autos_data.json';

const _vehicles = <Map<String, Object>>[
  {
    'id': 'car-corolla',
    'name': 'Toyota Corolla',
    'brand': 'Toyota',
    'category': 'Sedan',
    'kind': 'car',
    'dailyRate': 140,
    'image': 'assets/autos/corolla.jpg',
    'transmission': 'Automatic',
    'seats': 5,
    'fuel': 'Gasoline',
  },
  {
    'id': 'car-wrangler',
    'name': 'Jeep Wrangler',
    'brand': 'Jeep',
    'category': 'SUV',
    'kind': 'car',
    'dailyRate': 260,
    'image': 'assets/autos/wrangler.jpg',
    'transmission': 'Manual',
    'seats': 5,
    'fuel': 'Gasoline',
  },
  {
    'id': 'car-tesla',
    'name': 'Tesla Model 3',
    'brand': 'Tesla',
    'category': 'Electric',
    'kind': 'car',
    'dailyRate': 380,
    'image': 'assets/autos/tesla.jpg',
    'transmission': 'Automatic',
    'seats': 5,
    'fuel': 'Electric',
  },
  {
    'id': 'car-mustang',
    'name': 'Ford Mustang',
    'brand': 'Ford',
    'category': 'Sport',
    'kind': 'car',
    'dailyRate': 340,
    'image': 'assets/autos/ford.jpg',
    'transmission': 'Automatic',
    'seats': 4,
    'fuel': 'Gasoline',
  },
  {
    'id': 'car-i10',
    'name': 'Hyundai i10',
    'brand': 'Hyundai',
    'category': 'City',
    'kind': 'car',
    'dailyRate': 110,
    'image': 'assets/autos/hyundai.jpg',
    'transmission': 'Manual',
    'seats': 5,
    'fuel': 'Gasoline',
  },
  {
    'id': 'car-qx50',
    'name': 'Infiniti QX50',
    'brand': 'Infiniti',
    'category': 'SUV',
    'kind': 'car',
    'dailyRate': 420,
    'image': 'assets/autos/infiniti.jpg',
    'transmission': 'Automatic',
    'seats': 5,
    'fuel': 'Gasoline',
  },
  {
    'id': 'car-duster',
    'name': 'Dacia Duster',
    'brand': 'Dacia',
    'category': 'SUV',
    'kind': 'car',
    'dailyRate': 190,
    'image': 'assets/autos/dacia.jpg',
    'transmission': 'Manual',
    'seats': 5,
    'fuel': 'Gasoline',
  },
  {
    'id': 'moto-scooter',
    'name': 'Scooter urbana 150',
    'brand': 'Urbana',
    'category': 'Scooter',
    'kind': 'motorcycle',
    'dailyRate': 65,
    'image': 'assets/motos/scooter-urbana-150.png',
    'transmission': 'Automatic',
    'seats': 2,
    'engineCc': 150,
    'fuel': 'Gasoline',
  },
  {
    'id': 'moto-street',
    'name': 'Moto urbana 200',
    'brand': 'Street',
    'category': 'Street',
    'kind': 'motorcycle',
    'dailyRate': 85,
    'image': 'assets/motos/moto-street-200.png',
    'transmission': 'Manual',
    'seats': 2,
    'engineCc': 200,
    'fuel': 'Gasoline',
  },
  {
    'id': 'moto-adventure',
    'name': 'Moto adventure 300',
    'brand': 'Adventure',
    'category': 'Adventure',
    'kind': 'motorcycle',
    'dailyRate': 125,
    'image': 'assets/motos/moto-adventure-300.png',
    'transmission': 'Manual',
    'seats': 2,
    'engineCc': 300,
    'fuel': 'Gasoline',
  },
];

Future<void> main() async {
  final store = _JsonStore(File(_storeFile));
  await store.initialize();
  final server = await HttpServer.bind(
    InternetAddress(_bindHost),
    _port,
    shared: true,
  );
  stdout.writeln(
    'Renta Autos API listening on http://${server.address.address}:${server.port}',
  );
  stdout.writeln('Persistent test data: ${File(_storeFile).absolute.path}');
  await for (final request in server) {
    unawaited(_handle(request, store));
  }
}

Future<void> _handle(HttpRequest request, _JsonStore store) async {
  request.response.headers.contentType = ContentType.json;
  request.response.headers.set('Cache-Control', 'no-store');
  try {
    final path = request.uri.path;
    if (request.method == 'GET' && path == '/health') {
      return _send(request, 200, {'ok': true});
    }
    if (request.method == 'GET' && path == '/api/vehicles') {
      return _send(request, 200, {'vehicles': _vehicles});
    }
    if (request.method == 'GET' && path == '/api/favorites') {
      return _send(request, 200, {'ids': (await store.read())['favorites']});
    }
    if (path == '/api/favorites' && request.method == 'PUT') {
      final body = await _body(request);
      final id = body['vehicleId'] as String?;
      if (!_vehicles.any((vehicle) => vehicle['id'] == id)) {
        return _send(request, 400, {'error': 'Unknown vehicle'});
      }
      final ids = await store.update((data) {
        final list = (data['favorites'] as List<dynamic>);
        if (!list.contains(id)) list.add(id);
        return List<String>.from(list);
      });
      return _send(request, 200, {'ids': ids});
    }
    if (path.startsWith('/api/favorites/') && request.method == 'DELETE') {
      final id = Uri.decodeComponent(path.split('/').last);
      final ids = await store.update((data) {
        (data['favorites'] as List<dynamic>).remove(id);
        return List<String>.from(data['favorites'] as List<dynamic>);
      });
      return _send(request, 200, {'ids': ids});
    }
    if (request.method == 'GET' && path == '/api/reservations') {
      final status = request.uri.queryParameters['status'] ?? 'all';
      final all = List<Map<String, dynamic>>.from(
        (await store.read())['reservations'] as List<dynamic>,
      );
      final filtered =
          all.where((item) {
            if (status == 'active') {
              return item['status'] != 'cancelled' &&
                  DateTime.parse(item['end'] as String).isAfter(DateTime.now());
            }
            if (status == 'history') {
              return item['status'] == 'cancelled' ||
                  !DateTime.parse(item['end'] as String)
                      .isAfter(DateTime.now());
            }
            return true;
          }).toList()..sort(
            (a, b) =>
                (b['createdAt'] as String).compareTo(a['createdAt'] as String),
          );
      return _send(request, 200, {'reservations': filtered});
    }
    if (request.method == 'POST' && path == '/api/reservations') {
      final body = await _body(request);
      final vehicleId = body['vehicleId'] as String?;
      final vehicle = _vehicles
          .where((item) => item['id'] == vehicleId)
          .firstOrNull;
      final start = DateTime.tryParse(body['start'] as String? ?? '');
      final end = DateTime.tryParse(body['end'] as String? ?? '');
      final companyId = body['companyId'] as String?;
      final companyName = body['companyName'] as String?;
      final companyAddress = body['companyAddress'] as String?;
      final companyLat = (body['companyLat'] as num?)?.toDouble();
      final companyLng = (body['companyLng'] as num?)?.toDouble();
      final customerName = (body['customerName'] as String? ?? '').trim();
      final country = (body['country'] as String? ?? '').trim();
      if (customerName.length < 2 ||
          customerName.length > 100 ||
          country.isEmpty ||
          country.length > 60) {
        return _send(request, 400, {
          'error': 'Indica el nombre del cliente y el pais para la factura.',
        });
      }
      final validOsmId =
          companyId != null &&
          RegExp(r'^(node|way|relation)/\d+$').hasMatch(companyId);
      if (vehicle == null ||
          start == null ||
          end == null ||
          !end.isAfter(start) ||
          !validOsmId ||
          companyLat == null ||
          companyLng == null ||
          companyLat < -90 ||
          companyLat > 90 ||
          companyLng < -180 ||
          companyLng > 180) {
        return _send(request, 400, {
          'error': 'Selecciona un vehiculo, fechas y una empresa de OpenStreetMap validos.',
        });
      }
      final today = DateTime.now();
      final startDay = DateTime(start.year, start.month, start.day);
      final todayDay = DateTime(today.year, today.month, today.day);
      if (startDay.isBefore(todayDay)) {
        return _send(request, 400, {
          'error': 'Start date cannot be in the past.',
        });
      }
      final days = end.difference(start).inDays;
      if (days < 1 || days > 90) {
        return _send(request, 400, {
          'error': 'Rental length must be between 1 and 90 days.',
        });
      }
      final reservationId = DateTime.now().microsecondsSinceEpoch.toString();
      final reservation = <String, Object>{
        'id': reservationId,
        'invoiceId': 'FAC-$reservationId',
        'customerName': customerName,
        'country': country,
        'vehicleId': vehicleId!,
        'vehicleName': vehicle['name']!,
        'kind': vehicle['kind']!,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'days': days,
        'dailyRate': vehicle['dailyRate']!,
        'estimate': (vehicle['dailyRate'] as num) * days,
        'companyId': companyId,
        'companyName': companyName ?? 'Empresa de alquiler',
        'companyAddress': companyAddress ?? '',
        'companyLat': companyLat,
        'companyLng': companyLng,
        'dataSource': 'openstreetmap',
        'status': 'request_pending',
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      };
      await store.update((data) {
        (data['reservations'] as List<dynamic>).add(reservation);
        return null;
      });
      return _send(request, 201, {'reservation': reservation});
    }
    final cancel = RegExp(r'^/api/reservations/([^/]+)/cancel$')
        .firstMatch(path);
    if (request.method == 'POST' && cancel != null) {
      final id = Uri.decodeComponent(cancel.group(1)!);
      final reservation = await store.update((data) {
        final list = data['reservations'] as List<dynamic>;
        final index = list.indexWhere(
          (item) => (item as Map<String, dynamic>)['id'] == id,
        );
        if (index < 0) return null;
        final item = Map<String, dynamic>.from(
          list[index] as Map<String, dynamic>,
        );
        if (item['status'] != 'request_pending') return null;
        item['status'] = 'cancelled';
        list[index] = item;
        return item;
      });
      if (reservation == null) {
        return _send(request, 404, {'error': 'Pending request not found.'});
      }
      return _send(request, 200, {'reservation': reservation});
    }
    if (request.method == 'GET' && path == '/api/settings') {
      final data = await store.read();
      return _send(request, 200, {'theme': data['theme']});
    }
    if (request.method == 'PUT' && path == '/api/settings') {
      final theme = (await _body(request))['theme'] as String?;
      if (!['system', 'light', 'dark'].contains(theme)) {
        return _send(request, 400, {'error': 'Invalid theme'});
      }
      await store.update((data) {
        data['theme'] = theme!;
        return theme;
      });
      return _send(request, 200, {'theme': theme});
    }
    if (request.method == 'GET' && path == '/api/companies/nearby') {
      final lat = double.tryParse(request.uri.queryParameters['lat'] ?? '');
      final lng = double.tryParse(request.uri.queryParameters['lng'] ?? '');
      final radius =
          int.tryParse(request.uri.queryParameters['radius'] ?? '8000') ?? 8000;
      final kind = request.uri.queryParameters['kind'] ?? 'car';
      if (lat == null ||
          lng == null ||
          lat < -90 ||
          lat > 90 ||
          lng < -180 ||
          lng > 180 ||
          radius < 500 ||
          radius > 50000 ||
          !['car', 'motorcycle'].contains(kind)) {
        return _send(request, 400, {
          'error': 'Indica coordenadas, radio y tipo de vehiculo validos.',
        });
      }
      final companies = await _searchOpenStreetMap(
        lat: lat,
        lng: lng,
        radius: radius,
        kind: kind,
      );
      return _send(request, 200, {
        'companies': companies,
        'source': 'OpenStreetMap',
        'kind': kind,
      });
    }
    return _send(request, 404, {'error': 'Endpoint not found'});
  } on FormatException catch (error) {
    _send(request, 400, {'error': error.message});
  } on _OsmException catch (error) {
    _send(request, error.statusCode, {'error': error.message});
  } catch (error, stack) {
    stderr.writeln('API error: $error\n$stack');
    _send(request, 500, {'error': 'Internal server error'});
  }
}

Future<List<Map<String, dynamic>>> _searchOpenStreetMap({
  required double lat,
  required double lng,
  required int radius,
  required String kind,
}) async {
  final cacheKey =
      '$kind:${lat.toStringAsFixed(3)}:${lng.toStringAsFixed(3)}:$radius';
  final cached = _nearbyCache[cacheKey];
  if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
    return cached.companies;
  }
  final query = kind == 'car'
      ? '[out:json][timeout:18];(nwr(around:$radius,$lat,$lng)["amenity"="car_rental"];nwr(around:$radius,$lat,$lng)["rental"~"(^|;)car(;|\$)",i];);out center tags;'
      : '[out:json][timeout:18];(nwr(around:$radius,$lat,$lng)["amenity"="motorcycle_rental"];nwr(around:$radius,$lat,$lng)["rental"~"(^|;)(motorcycle|moped)(;|\$)",i];);out center tags;';
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  client.userAgent = 'RentaAutosDemo/1.0';
  try {
    final request = await client.postUrl(
      Uri.https('overpass-api.de', '/api/interpreter'),
    );
    request.headers.contentType = ContentType(
      'application',
      'x-www-form-urlencoded',
      charset: 'utf-8',
    );
    request.write('data=${Uri.encodeQueryComponent(query)}');
    final response = await request.close().timeout(const Duration(seconds: 24));
    final text = await utf8.decoder.bind(response).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      stderr.writeln('Overpass API ${response.statusCode}: $text');
      throw _OsmException(
        response.statusCode == 429 ? 429 : 503,
        'OpenStreetMap no pudo completar la busqueda. Intenta nuevamente en unos segundos.',
      );
    }
    final decoded = jsonDecode(text) as Map<String, dynamic>;
    final elements = decoded['elements'] as List<dynamic>? ?? const [];
    final companies = <Map<String, dynamic>>[];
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
      ].whereType<String>().where((v) => v.isNotEmpty).join(' ');
      final address =
          (tags['addr:full'] as String?) ??
          [
            street,
            tags['addr:suburb'],
            tags['addr:city'],
          ].whereType<String>().where((v) => v.isNotEmpty).join(', ');
      companies.add({
        'id': osmId,
        'name': name.trim(),
        'address': address.isNotEmpty
            ? address
            : 'Direccion no registrada en OSM',
        'latitude': placeLat,
        'longitude': placeLng,
        'distanceMeters': _distanceMeters(lat, lng, placeLat, placeLng),
        'primaryType': tags['amenity'] ?? tags['rental'] ?? '',
      });
    }
    companies.sort(
      (a, b) => (a['distanceMeters'] as double).compareTo(
        b['distanceMeters'] as double,
      ),
    );
    _nearbyCache[cacheKey] = _NearbyCacheEntry(
      DateTime.now().add(const Duration(minutes: 2)),
      companies,
    );
    return companies;
  } on TimeoutException {
    throw _OsmException(
      504,
      'OpenStreetMap tardo demasiado en responder. Intenta otra vez.',
    );
  } on SocketException {
    throw _OsmException(
      503,
      'El servicio de la PC no puede comunicarse con OpenStreetMap.',
    );
  } finally {
    client.close(force: true);
  }
}

class _OsmException implements Exception {
  const _OsmException(this.statusCode, this.message);
  final int statusCode;
  final String message;
}

class _NearbyCacheEntry {
  const _NearbyCacheEntry(this.expiresAt, this.companies);
  final DateTime expiresAt;
  final List<Map<String, dynamic>> companies;
}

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

Future<Map<String, dynamic>> _body(HttpRequest request) async {
  final text = await utf8.decoder.bind(request).join();
  if (text.isEmpty) return <String, dynamic>{};
  return jsonDecode(text) as Map<String, dynamic>;
}

void _send(HttpRequest request, int status, Map<String, Object?> body) {
  request.response.statusCode = status;
  request.response.write(jsonEncode(body));
  request.response.close();
}

class _JsonStore {
  _JsonStore(this.file);
  final File file;
  Future<void> _tail = Future<void>.value();

  Future<void> initialize() async {
    await file.parent.create(recursive: true);
    if (!await file.exists()) await file.writeAsString(jsonEncode(_emptyData));
  }

  Future<Map<String, dynamic>> read() async {
    try {
      return Map<String, dynamic>.from(
        jsonDecode(await file.readAsString()) as Map,
      );
    } on FormatException {
      return _copyEmpty();
    }
  }

  Future<T> update<T>(T Function(Map<String, dynamic>) mutate) {
    final done = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        final data = await read();
        final result = mutate(data);
        await file.writeAsString(jsonEncode(data), flush: true);
        done.complete(result);
      } catch (error, stack) {
        done.completeError(error, stack);
      }
    });
    return done.future;
  }

  static const _emptyData = {
    'favorites': <String>[],
    'reservations': <Object>[],
    'theme': 'system',
  };
  static Map<String, dynamic> _copyEmpty() => {
    'favorites': <String>[],
    'reservations': <Object>[],
    'theme': 'system',
  };
}

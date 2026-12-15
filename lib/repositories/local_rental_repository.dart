import 'dart:io';
import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../models/rental_company.dart';
import '../models/solicitud_reserva.dart';
import '../models/vehiculo.dart';
import '../models/support_record.dart';
import '../services/osm_company_search.dart';
import '../services/local_data_cipher.dart';
import '../services/secure_photo_store.dart';

import 'dart:convert';

import 'rental_repository.dart';
import '../models/payment_method.dart';
import '../models/driver_license.dart';

class LocalRentalRepository implements RentalRepository {
  @override
  Future<List<CatalogCompany>> companyCatalog() async => [];
  @override
  Future<CatalogCompany> saveCatalogCompany(CatalogCompany company) async =>
      throw UnsupportedError('El catálogo de empresas utiliza Drift.');
  @override
  Future<void> deleteCatalogCompany(String id) async =>
      throw UnsupportedError('El catálogo de empresas utiliza Drift.');
  @override
  Future<List<DriverLicense>> driverLicenses() async =>
      throw UnsupportedError('Las licencias múltiples utilizan Drift.');
  @override
  Future<DriverLicense> saveDriverLicense(DriverLicense license) async =>
      throw UnsupportedError('Las licencias múltiples utilizan Drift.');
  @override
  Future<void> deleteDriverLicense(String id) async =>
      throw UnsupportedError('Las licencias múltiples utilizan Drift.');
  LocalRentalRepository({
    this.databasePath,
    OsmCompanySearch? companySearch,
    LocalDataCipher? cipher,
  }) : _companySearch = companySearch ?? OsmCompanySearch(),
       _cipher = cipher ?? AndroidKeystoreCipher();

  final String? databasePath;
  final OsmCompanySearch _companySearch;
  final LocalDataCipher _cipher;
  Database? _database;
  static final _random = Random.secure();

  Future<Database> get _db async {
    if (_database != null) return _database!;
    final path =
        databasePath ??
        '${await getDatabasesPath()}${Platform.pathSeparator}renta_autos.db';
    _database = await openDatabase(
      path,
      version: 3,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    return _database!;
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE profile ADD COLUMN private_data TEXT');
      await db.transaction((txn) async {
        for (final row in await txn.query('profile')) {
          final payload = jsonEncode({
            'name': row['name'],
            'country': row['country'],
          });
          await txn.update(
            'profile',
            {
              'name': '',
              'country': '',
              'private_data': await _cipher.encrypt(payload),
            },
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
        for (final row in await txn.query('reservations')) {
          await txn.update(
            'reservations',
            {
              'customer_name': await _encryptField(
                row['customer_name']! as String,
              ),
              'country': await _encryptField(row['country']! as String),
            },
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      });
    }
    if (oldVersion < 3) {
      await db.execute(
        'CREATE TABLE support_records (id TEXT PRIMARY KEY, payload TEXT NOT NULL, created_at TEXT NOT NULL)',
      );
    }
  }

  Future<String> _encryptField(String value) async =>
      value.startsWith('enc:v1:') ? value : _cipher.encrypt(value);
  Future<String> _decryptField(String value) => _cipher.decrypt(value);
  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE vehicles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        brand TEXT NOT NULL,
        category TEXT NOT NULL,
        kind TEXT NOT NULL,
        daily_rate REAL NOT NULL,
        image TEXT NOT NULL,
        transmission TEXT NOT NULL,
        seats INTEGER NOT NULL,
        engine_cc INTEGER,
        fuel TEXT NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE favorites (
        vehicle_id TEXT PRIMARY KEY,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE reservations (
        id TEXT PRIMARY KEY,
        invoice_id TEXT NOT NULL UNIQUE,
        customer_name TEXT NOT NULL,
        country TEXT NOT NULL,
        vehicle_id TEXT NOT NULL,
        vehicle_name TEXT NOT NULL,
        kind TEXT NOT NULL,
        start TEXT NOT NULL,
        end TEXT NOT NULL,
        days INTEGER NOT NULL,
        daily_rate REAL NOT NULL,
        insurance REAL NOT NULL DEFAULT 0,
        service_fee REAL NOT NULL DEFAULT 0,
        estimate REAL NOT NULL,
        company_id TEXT NOT NULL,
        company_name TEXT,
        company_address TEXT,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL,
        country TEXT NOT NULL,
        private_data TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE support_records (
        id TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE company_searches (
        query_key TEXT PRIMARY KEY,
        kind TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        radius_meters INTEGER NOT NULL,
        fetched_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE cached_companies (
        query_key TEXT NOT NULL,
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        primary_type TEXT NOT NULL,
        PRIMARY KEY (query_key, id)
      )
    ''');
  }

  @override
  Future<void> initialize(List<Vehiculo> initialVehicles) async {
    final db = await _db;
    await db.transaction((txn) async {
      for (var index = 0; index < initialVehicles.length; index++) {
        final vehicle = initialVehicles[index];
        await txn.insert(
          'vehicles',
          _vehicleToRow(vehicle, index),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await txn.insert('app_settings', {
        'key': 'theme',
        'value': 'system',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('app_settings', {
        'key': 'insurance_cents',
        'value': '0',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('app_settings', {
        'key': 'service_fee_cents',
        'value': '0',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }

  Map<String, Object?> _vehicleToRow(Vehiculo vehicle, int index) => {
    'id': vehicle.id,
    'name': vehicle.nombre,
    'brand': vehicle.marca,
    'category': vehicle.categoria,
    'kind': vehicle.tipo,
    'daily_rate': vehicle.precioDiario,
    'image': vehicle.imagen,
    'transmission': vehicle.transmision,
    'seats': vehicle.asientos,
    'engine_cc': vehicle.cilindradaCc,
    'fuel': vehicle.combustible,
    'sort_order': index,
  };

  Vehiculo _vehicleFromRow(Map<String, Object?> row) => Vehiculo(
    id: row['id']! as String,
    nombre: row['name']! as String,
    marca: row['brand']! as String,
    categoria: row['category']! as String,
    tipo: row['kind']! as String,
    precioDiario: (row['daily_rate']! as num).toDouble(),
    imagen: row['image']! as String,
    transmision: row['transmission']! as String,
    asientos: row['seats']! as int,
    cilindradaCc: row['engine_cc'] as int?,
    combustible: row['fuel']! as String,
  );

  @override
  Future<void> replaceCompanyVehicles(List<Vehiculo> vehicles) async {
    // Repositorio heredado (sqflite): no admite flota de empresas.
  }

  @override
  Future<List<Vehiculo>> vehicles() async {
    final rows = await (await _db).query('vehicles', orderBy: 'sort_order');
    return rows.map(_vehicleFromRow).toList(growable: false);
  }

  @override
  Future<Set<String>> favorites() async {
    final rows = await (await _db).query('favorites', columns: ['vehicle_id']);
    return rows.map((row) => row['vehicle_id']! as String).toSet();
  }

  @override
  Future<void> setFavorite(String vehicleId, bool favorite) async {
    final db = await _db;
    if (favorite) {
      await db.insert('favorites', {
        'vehicle_id': vehicleId,
        'created_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete(
        'favorites',
        where: 'vehicle_id = ?',
        whereArgs: [vehicleId],
      );
    }
  }

  @override
  Future<List<SolicitudReserva>> reservations() async {
    final rows = await (await _db).query(
      'reservations',
      orderBy: 'created_at DESC',
    );
    return Future.wait(rows.map(_reservationFromRow));
  }

  Future<SolicitudReserva> _reservationFromRow(
    Map<String, Object?> row,
  ) async => SolicitudReserva(
    id: row['id']! as String,
    facturaId: row['invoice_id']! as String,
    cliente: await _decryptField(row['customer_name']! as String),
    pais: await _decryptField(row['country']! as String),
    vehiculoId: row['vehicle_id']! as String,
    vehiculoNombre: row['vehicle_name']! as String,
    tipo: row['kind']! as String,
    inicio: DateTime.parse(row['start']! as String),
    fin: DateTime.parse(row['end']! as String),
    dias: row['days']! as int,
    tarifaDiaria: (row['daily_rate']! as num).toDouble(),
    seguro: (row['insurance']! as num).toDouble(),
    tasaServicio: (row['service_fee']! as num).toDouble(),
    total: (row['estimate']! as num).toDouble(),
    lugarId: row['company_id']! as String,
    empresaNombre: row['company_name'] as String?,
    empresaDireccion: row['company_address'] as String?,
    estado: row['status']! as String,
  );

  Future<Map<String, Object?>> _reservationToRow(
    SolicitudReserva reservation,
  ) async => {
    'id': reservation.id,
    'invoice_id': reservation.facturaId,
    'customer_name': await _encryptField(reservation.cliente),
    'country': await _encryptField(reservation.pais),
    'vehicle_id': reservation.vehiculoId,
    'vehicle_name': reservation.vehiculoNombre,
    'kind': reservation.tipo,
    'start': reservation.inicio.toIso8601String(),
    'end': reservation.fin.toIso8601String(),
    'days': reservation.dias,
    'daily_rate': reservation.tarifaDiaria,
    'insurance': reservation.seguro,
    'service_fee': reservation.tasaServicio,
    'estimate': reservation.total,
    'company_id': reservation.lugarId,
    'company_name': reservation.empresaNombre,
    'company_address': reservation.empresaDireccion,
    'status': reservation.estado,
    'created_at': DateTime.now().toUtc().toIso8601String(),
  };

  @override
  Future<SolicitudReserva> createReservation({
    required Vehiculo vehicle,
    required DateTime start,
    required DateTime end,
    required RentalCompany company,
    required String customerName,
    required String country,
    PaymentMethod? paymentMethod,
    String? licenseId,
    ReservationApproval? approval,
    RegisteredPayment? registeredPayment,
  }) async {
    if (registeredPayment != null) {
      throw UnsupportedError("Los métodos registrados utilizan Drift.");
    }
    if (approval != null) {
      throw UnsupportedError('La aceptación de solicitudes utiliza Drift.');
    }
    if (paymentMethod != null) {
      throw UnsupportedError(
        'El repositorio anterior no admite métodos de pago. Usa Drift.',
      );
    }
    final name = customerName.trim();
    final normalizedCountry = country.trim();
    if (name.length < 2 || name.length > 100 || normalizedCountry.isEmpty) {
      throw ArgumentError('Escribe el nombre y país del cliente.');
    }
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    final endUtc = DateTime.utc(end.year, end.month, end.day);
    final today = DateTime.now();
    final todayUtc = DateTime.utc(today.year, today.month, today.day);
    final days = endUtc.difference(startUtc).inDays;
    if (startUtc.isBefore(todayUtc) || days < 1 || days > 90) {
      throw ArgumentError(
        'El alquiler debe comenzar hoy o después y durar de 1 a 90 días.',
      );
    }
    final price = await pricing();
    final dailyRateCents = (vehicle.precioDiario * 100).round();
    final totalCents =
        dailyRateCents * days + price.insuranceCents + price.serviceFeeCents;
    final id =
        'local-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(0x100000000)}';
    final reservation = SolicitudReserva(
      id: id,
      facturaId: 'FAC-$id',
      cliente: name,
      pais: normalizedCountry,
      vehiculoId: vehicle.id,
      vehiculoNombre: vehicle.nombre,
      tipo: vehicle.tipo,
      inicio: startUtc,
      fin: endUtc,
      dias: days,
      tarifaDiaria: dailyRateCents / 100,
      seguro: price.insurance,
      tasaServicio: price.serviceFee,
      total: totalCents / 100,
      lugarId: company.id,
      empresaNombre: company.name,
      empresaDireccion: company.address,
      estado: 'request_pending',
    );
    await (await _db).insert(
      'reservations',
      await _reservationToRow(reservation),
    );
    return reservation;
  }

  @override
  Future<SolicitudReserva> cancelReservation(String id) async {
    final db = await _db;
    final changed = await db.update(
      'reservations',
      {'status': 'cancelled'},
      where: 'id = ? AND status = ?',
      whereArgs: [id, 'request_pending'],
    );
    if (changed == 0) throw StateError('La solicitud ya no está pendiente.');
    final rows = await db.query(
      'reservations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return _reservationFromRow(rows.single);
  }

  @override
  Future<SolicitudReserva> completeReservation(String id) async {
    final db = await _db;
    await db.update(
      'reservations',
      {'status': 'completed'},
      where: 'id = ? AND status <> ?',
      whereArgs: [id, 'cancelled'],
    );
    final rows = await db.query(
      'reservations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) throw StateError('La reserva no existe.');
    final reservation = await _reservationFromRow(rows.single);
    if (reservation.estado == 'cancelled') {
      throw StateError('Una reserva cancelada no se puede finalizar.');
    }
    return reservation;
  }

  Future<String> _setting(String key, String fallback) async {
    final rows = await (await _db).query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? fallback : rows.single['value']! as String;
  }

  Future<void> _saveSetting(String key, String value) async {
    await (await _db).insert('app_settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<String> language() => _setting('language', 'es');
  @override
  Future<void> setLanguage(String code) async {
    if (!const ['es', 'en', 'pt'].contains(code)) {
      throw ArgumentError.value(code, 'language');
    }
    await _saveSetting('language', code);
  }

  @override
  Future<String> theme() => _setting('theme', 'system');

  @override
  Future<PaymentMethod?> preferredPayment() async => null;

  @override
  Future<void> setPreferredPayment(PaymentMethod? method) async {
    throw UnsupportedError(
      'La preferencia de pago utiliza el repositorio de Drift.',
    );
  }

  @override
  Future<void> setTheme(String theme) async {
    if (!const ['system', 'light', 'dark'].contains(theme)) {
      throw ArgumentError.value(theme, 'theme', 'Tema no válido.');
    }
    await _saveSetting('theme', theme);
  }

  @override
  Future<List<RegisteredPayment>> registeredPayments() async => [];
  @override
  Future<void> saveRegisteredPayment(RegisteredPayment account) async =>
      throw UnsupportedError("Usa Drift.");
  @override
  Future<void> deleteRegisteredPayment(PaymentMethod method) async =>
      throw UnsupportedError("Usa Drift.");
  @override
  Future<RentalProfile?> profile() async {
    final rows = await (await _db).query('profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    final row = rows.single;
    final stored = row['private_data'] as String?;
    if (stored == null || stored.isEmpty) {
      return RentalProfile(
        name: row['name']! as String,
        country: row['country']! as String,
      );
    }
    return _profileFromJson(
      jsonDecode(await _cipher.decrypt(stored)) as Map<String, dynamic>,
    );
  }

  RentalProfile _profileFromJson(Map<String, dynamic> json) => RentalProfile(
    name: json['name'] as String? ?? '',
    country: json['country'] as String? ?? '',
    documentType: json['documentType'] as String? ?? 'DNI',
    documentNumber: json['documentNumber'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    email: json['email'] as String? ?? '',
    address: json['address'] as String? ?? '',
    licenseNumber: json['licenseNumber'] as String? ?? '',
    licenseCategory: json['licenseCategory'] as String? ?? '',
    licenseRestrictions: json['licenseRestrictions'] as String? ?? '',
    licenseIssuedAt: DateTime.tryParse(
      json['licenseIssuedAt'] as String? ?? '',
    ),
    licenseExpiresAt: DateTime.tryParse(
      json['licenseExpiresAt'] as String? ?? '',
    ),
    licenseFrontPath: json['licenseFrontPath'] as String?,
    licenseBackPath: json['licenseBackPath'] as String?,
  );

  Map<String, Object?> _profileToJson(RentalProfile v) => {
    'name': v.name.trim(),
    'country': v.country.trim(),
    'documentType': v.documentType,
    'documentNumber': v.documentNumber.trim(),
    'phone': v.phone.trim(),
    'email': v.email.trim(),
    'address': v.address.trim(),
    'licenseNumber': v.licenseNumber.trim(),
    'licenseCategory': v.licenseCategory.trim(),
    'licenseRestrictions': v.licenseRestrictions.trim(),
    'licenseIssuedAt': v.licenseIssuedAt?.toIso8601String(),
    'licenseExpiresAt': v.licenseExpiresAt?.toIso8601String(),
    'licenseFrontPath': v.licenseFrontPath,
    'licenseBackPath': v.licenseBackPath,
  };

  @override
  Future<void> saveProfile(RentalProfile profile) async {
    final name = profile.name.trim(), country = profile.country.trim();
    if (name.length < 2 || name.length > 100 || country.isEmpty) {
      throw ArgumentError('Escribe un nombre y país válidos.');
    }
    final document = profile.documentNumber.trim();
    if (document.isNotEmpty &&
        !(profile.documentType == 'DNI'
            ? RegExp(r'^\d{8}$').hasMatch(document)
            : RegExp(r'^[a-zA-Z0-9]{6,12}$').hasMatch(document))) {
      throw ArgumentError('Revisa el formato del documento.');
    }
    if (profile.email.isNotEmpty &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(profile.email.trim())) {
      throw ArgumentError('Escribe un correo válido.');
    }
    if (profile.licenseIssuedAt != null &&
        profile.licenseExpiresAt != null &&
        !profile.licenseExpiresAt!.isAfter(profile.licenseIssuedAt!)) {
      throw ArgumentError(
        'La fecha de vencimiento debe ser posterior a la emisión.',
      );
    }
    final payload = await _cipher.encrypt(jsonEncode(_profileToJson(profile)));
    await (await _db).insert('profile', {
      'id': 1,
      'name': '',
      'country': '',
      'private_data': payload,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> clearProfile() async {
    final saved = await profile();
    final photos = SecurePhotoStore();
    await photos.delete(saved?.licenseFrontPath);
    await photos.delete(saved?.licenseBackPath);
    await (await _db).delete('profile', where: 'id = 1');
  }

  @override
  Future<List<SupportRecord>> supportRecords() async {
    final rows = await (await _db).query(
      'support_records',
      orderBy: 'created_at DESC',
    );
    final records = <SupportRecord>[];
    for (final row in rows) {
      final json = jsonDecode(
        await _cipher.decrypt(row['payload']! as String),
      ) as Map<String, dynamic>;
      records.add(
        SupportRecord(
          id: json['id'] as String,
          kind: json['kind'] as String,
          title: json['title'] as String,
          description: json['description'] as String,
          occurredAt: DateTime.parse(json['occurredAt'] as String),
          location: json['location'] as String,
          photoNames: (json['photoNames'] as List<dynamic>).cast<String>(),
          status: json['status'] as String,
        ),
      );
    }
    return records;
  }

  @override
  Future<void> saveSupportRecord(SupportRecord record) async {
    if (!const ['incident', 'ticket'].contains(record.kind) ||
        record.description.trim().length < 3) {
      throw ArgumentError('Escribe una descripción válida para el reporte.');
    }
    if (record.photoNames.length > 3) {
      throw ArgumentError('Puedes adjuntar hasta 3 fotos.');
    }
    final payload = jsonEncode({
      'id': record.id,
      'kind': record.kind,
      'title': record.title.trim(),
      'description': record.description.trim(),
      'occurredAt': record.occurredAt.toIso8601String(),
      'location': record.location.trim(),
      'photoNames': record.photoNames,
      'status': record.status,
    });
    await (await _db).insert('support_records', {
      'id': record.id,
      'payload': await _cipher.encrypt(payload),
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<RentalPricing> pricing() async => RentalPricing(
    insuranceCents: int.tryParse(await _setting('insurance_cents', '0')) ?? 0,
    serviceFeeCents:
        int.tryParse(await _setting('service_fee_cents', '0')) ?? 0,
  );

  @override
  Future<void> savePricing(RentalPricing pricing) async {
    if (pricing.insuranceCents < 0 || pricing.serviceFeeCents < 0) {
      throw ArgumentError('Los cargos no pueden ser negativos.');
    }
    await (await _db).transaction((txn) async {
      await txn.insert('app_settings', {
        'key': 'insurance_cents',
        'value': '${pricing.insuranceCents}',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('app_settings', {
        'key': 'service_fee_cents',
        'value': '${pricing.serviceFeeCents}',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<List<RentalCompany>?> _freshQueryCache({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  }) async {
    final key = _queryKey(kind, latitude, longitude, radiusMeters);
    final searches = await (await _db).query(
      'company_searches',
      where: 'query_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (searches.isEmpty) return null;
    final fetchedAt = DateTime.tryParse(
      searches.single['fetched_at']! as String,
    );
    if (fetchedAt == null ||
        DateTime.now().toUtc().difference(fetchedAt).abs() >
            const Duration(minutes: 2)) {
      return null;
    }
    final rows = await (await _db).query(
      'cached_companies',
      where: 'query_key = ?',
      whereArgs: [key],
    );
    final companies = rows.map((row) {
      final companyLat = (row['latitude']! as num).toDouble();
      final companyLng = (row['longitude']! as num).toDouble();
      return RentalCompany(
        id: row['id']! as String,
        name: row['name']! as String,
        address: row['address']! as String,
        latitude: companyLat,
        longitude: companyLng,
        distanceMeters: _distanceMeters(
          latitude,
          longitude,
          companyLat,
          companyLng,
        ),
        primaryType: row['primary_type']! as String,
      );
    }).toList()..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return companies;
  }

  @override
  Future<CompanySearchResult> searchCompanies({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  }) async {
    final recent = await _freshQueryCache(
      latitude: latitude,
      longitude: longitude,
      kind: kind,
      radiusMeters: radiusMeters,
    );
    if (recent != null) {
      return CompanySearchResult(companies: recent, fromCache: true);
    }
    try {
      final companies = await _companySearch.search(
        latitude: latitude,
        longitude: longitude,
        kind: kind,
        radiusMeters: radiusMeters,
      );
      await _cacheCompanies(
        latitude: latitude,
        longitude: longitude,
        kind: kind,
        radiusMeters: radiusMeters,
        companies: companies,
      );
      return CompanySearchResult(companies: companies, fromCache: false);
    } on Exception catch (error) {
      final cached = await _nearbyCachedCompanies(
        latitude: latitude,
        longitude: longitude,
        kind: kind,
        radiusMeters: radiusMeters,
      );
      return CompanySearchResult(
        companies: cached,
        fromCache: true,
        notice: cached.isEmpty
            ? error is OsmSearchException
                  ? error.message
                  : 'No se pudo buscar locales. Inténtalo nuevamente; no hay resultados guardados para esta zona.'
            : 'No se pudo actualizar la búsqueda. Mostramos los locales guardados anteriormente.',
      );
    }
  }

  String _queryKey(
    String kind,
    double latitude,
    double longitude,
    int radius,
  ) =>
      '$kind:${latitude.toStringAsFixed(4)}:${longitude.toStringAsFixed(4)}:$radius';

  Future<void> _cacheCompanies({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
    required List<RentalCompany> companies,
  }) async {
    final db = await _db;
    final key = _queryKey(kind, latitude, longitude, radiusMeters);
    await db.transaction((txn) async {
      await txn.insert('company_searches', {
        'query_key': key,
        'kind': kind,
        'latitude': latitude,
        'longitude': longitude,
        'radius_meters': radiusMeters,
        'fetched_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.delete(
        'cached_companies',
        where: 'query_key = ?',
        whereArgs: [key],
      );
      for (final company in companies) {
        await txn.insert('cached_companies', {
          'query_key': key,
          'id': company.id,
          'name': company.name,
          'address': company.address,
          'latitude': company.latitude,
          'longitude': company.longitude,
          'primary_type': company.primaryType,
        });
      }
      final oldSearches = await txn.query(
        'company_searches',
        columns: ['query_key'],
        where: 'kind = ?',
        whereArgs: [kind],
        orderBy: 'fetched_at DESC',
        limit: 1000000,
        offset: 20,
      );
      for (final old in oldSearches) {
        final oldKey = old['query_key']! as String;
        await txn.delete(
          'cached_companies',
          where: 'query_key = ?',
          whereArgs: [oldKey],
        );
        await txn.delete(
          'company_searches',
          where: 'query_key = ?',
          whereArgs: [oldKey],
        );
      }
    });
  }

  Future<List<RentalCompany>> _nearbyCachedCompanies({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  }) async {
    final db = await _db;
    final searches = await db.query(
      'company_searches',
      where: 'kind = ?',
      whereArgs: [kind],
      orderBy: 'fetched_at DESC',
    );
    Map<String, Object?>? best;
    var bestDistance = double.infinity;
    for (final search in searches) {
      final distance = _distanceMeters(
        latitude,
        longitude,
        search['latitude']! as double,
        search['longitude']! as double,
      );
      final allowed = (search['radius_meters']! as int).clamp(
        500,
        radiusMeters,
      );
      if (distance <= allowed && distance < bestDistance) {
        best = search;
        bestDistance = distance;
      }
    }
    if (best == null) return const [];
    final queryKey = best['query_key']! as String;
    final rows = await db.query(
      'cached_companies',
      where: 'query_key = ?',
      whereArgs: [queryKey],
    );
    final results = rows
        .map(
          (row) => RentalCompany(
            id: row['id']! as String,
            name: row['name']! as String,
            address: row['address']! as String,
            latitude: row['latitude']! as double,
            longitude: row['longitude']! as double,
            distanceMeters: _distanceMeters(
              latitude,
              longitude,
              row['latitude']! as double,
              row['longitude']! as double,
            ),
            primaryType: row['primary_type']! as String,
          ),
        )
        .toList();
    results.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return results;
  }

  double _distanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLon = (lon2 - lon1) * pi / 180;
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) *
            cos(lat2 * pi / 180) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return earthRadius * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  @override
  Future<void> close() async {
    _companySearch.close();
    await _database?.close();
    _database = null;
  }
}

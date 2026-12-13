import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../database/database.dart';
import '../database/legacy_importer.dart';
import '../database/legacy_reader.dart';
import '../models/payment_method.dart';
import '../models/driver_license.dart';
import '../models/rental_company.dart';
import '../models/solicitud_reserva.dart';
import '../models/support_record.dart';
import '../models/vehiculo.dart';
import '../services/local_data_cipher.dart';
import '../services/osm_company_search.dart';
import '../services/rental_profile_codec.dart';
import 'rental_repository.dart';

class DriftRentalRepository implements RentalRepository {
  DriftRentalRepository({
    AppDatabase? database,
    this.ownerId = 'guest',
    LocalDataCipher? cipher,
    OsmCompanySearch? companySearch,
    LegacyLoader? legacyLoader,
    // Keep the public injection parameter; create the default database lazily.
    // ignore: prefer_initializing_formals
  }) : _database = database,
       _cipher = cipher ?? createLocalDataCipher(),
       _companySearch = companySearch ?? OsmCompanySearch(),
       _legacyLoader = legacyLoader ?? readLegacyDatabase {
    if (ownerId.isEmpty) throw ArgumentError.value(ownerId, 'ownerId');
  }

  AppDatabase? _database;
  AppDatabase get database => _database ??= AppDatabase();
  final String ownerId;
  final LocalDataCipher _cipher;
  final OsmCompanySearch _companySearch;
  final LegacyLoader _legacyLoader;
  Future<void>? _initialization;
  bool _closed = false;
  Future<void>? _closing;
  static final _random = Random.secure();

  @override
  Future<void> initialize(List<Vehiculo> initialVehicles) =>
      _initialization ??= _initialize(initialVehicles)
          .catchError((Object error, StackTrace trace) {
            _initialization = null;
            Error.throwWithStackTrace(error, trace);
          });

  Future<void> _initialize(List<Vehiculo> vehicles) async {
    final migrated = await (database.select(
      database.localMigrations,
    )..where((m) => m.id.equals(legacyImportId))).getSingleOrNull();
    final source = ownerId == 'guest' && migrated == null
        ? await _legacyLoader()
        : null;
    await database.transaction(() async {
      await database
          .into(database.profiles)
          .insert(
            ProfilesCompanion.insert(id: ownerId),
            mode: InsertMode.insertOrIgnore,
          );
      final marker = await (database.select(
        database.localMigrations,
      )..where((m) => m.id.equals(legacyImportId))).getSingleOrNull();
      if (ownerId == 'guest' && marker == null) {
        if (source != null) await importLegacyRows(database, source, _cipher);
        await database
            .into(database.localMigrations)
            .insert(LocalMigrationsCompanion.insert(id: legacyImportId));
      }
      for (var index = 0; index < vehicles.length; index++) {
        final vehicle = vehicles[index];
        await database
            .into(database.vehicles)
            .insert(
              VehiclesCompanion.insert(
                id: vehicle.id,
                name: vehicle.nombre,
                brand: vehicle.marca,
                category: vehicle.categoria,
                kind: vehicle.tipo,
                dailyRateCents: moneyToCents(vehicle.precioDiario),
                image: vehicle.imagen,
                transmission: vehicle.transmision,
                seats: vehicle.asientos,
                engineCc: Value(vehicle.cilindradaCc),
                fuel: vehicle.combustible,
                sortOrder: Value(index),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  Future<void> _ready() async {
    if (_closed) throw StateError('El repositorio está cerrado.');
    final initialized = _initialization;
    if (initialized == null) {
      throw StateError('Primero inicializa el repositorio.');
    }
    await initialized;
  }

  Future<DbProfile> _profileRow() async {
    await _ready();
    return (database.select(
      database.profiles,
    )..where((p) => p.id.equals(ownerId))).getSingle();
  }

  @override
  Future<List<Vehiculo>> vehicles() async {
    await _ready();
    final rows =
        await (database.select(database.vehicles)
              ..where((v) => v.archived.equals(false))
              ..orderBy([(v) => OrderingTerm.asc(v.sortOrder)]))
            .get();
    return rows
        .map(
          (r) => Vehiculo(
            id: r.id,
            nombre: r.name,
            marca: r.brand,
            categoria: r.category,
            tipo: r.kind,
            precioDiario: r.dailyRateCents / 100,
            imagen: r.image,
            transmision: r.transmission,
            asientos: r.seats,
            cilindradaCc: r.engineCc,
            combustible: r.fuel,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<Set<String>> favorites() async {
    await _ready();
    return (await (database.select(
          database.favorites,
        )..where((f) => f.ownerId.equals(ownerId))).get())
        .map((f) => f.vehicleId)
        .toSet();
  }

  @override
  Future<void> setFavorite(String vehicleId, bool favorite) async {
    await _ready();
    if (favorite) {
      await database
          .into(database.favorites)
          .insert(
            FavoritesCompanion.insert(ownerId: ownerId, vehicleId: vehicleId),
            mode: InsertMode.insertOrIgnore,
          );
    } else {
      await (database.delete(database.favorites)..where(
            (f) => f.ownerId.equals(ownerId) & f.vehicleId.equals(vehicleId),
          ))
          .go();
    }
  }

  Future<SolicitudReserva> _reservation(DbReservation r) async =>
      SolicitudReserva(
        approval: r.approvalData == null
            ? null
            : ReservationApproval.fromJson(
                jsonDecode(await _cipher.decrypt(r.approvalData!))
                    as Map<String, dynamic>,
              ),
        id: r.id,
        facturaId: r.invoiceId,
        cliente: await _cipher.decrypt(r.customerName),
        pais: await _cipher.decrypt(r.country),
        vehiculoId: r.vehicleId,
        vehiculoNombre: r.vehicleName,
        tipo: r.kind,
        inicio: r.startDate.toUtc(),
        fin: r.endDate.toUtc(),
        dias: r.days,
        tarifaDiaria: r.dailyRateCents / 100,
        seguro: r.insuranceCents / 100,
        tasaServicio: r.serviceFeeCents / 100,
        total: r.totalCents / 100,
        lugarId: r.companyId,
        empresaNombre: r.companyName,
        empresaDireccion: r.companyAddress,
        estado: r.status,
        paymentMethod: PaymentMethod.fromId(r.paymentMethod),
        driverLicense: r.licenseSnapshot == null
            ? null
            : DriverLicense.fromJson(
                r.licenseId ?? '',
                jsonDecode(await _cipher.decrypt(r.licenseSnapshot!))
                    as Map<String, dynamic>,
              ),
      );

  @override
  Future<List<SolicitudReserva>> reservations() async {
    await _ready();
    final rows =
        await (database.select(database.reservations)
              ..where((r) => r.ownerId.equals(ownerId))
              ..orderBy([(r) => OrderingTerm.desc(r.createdAt)]))
            .get();
    return Future.wait(rows.map(_reservation));
  }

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
  }) async {
    await _ready();
    if (ownerId != 'guest' && approval == null) {
      throw StateError('La cuenta debe aceptar el resumen antes de confirmar.');
    }
    final name = customerName.trim(), normalizedCountry = country.trim();
    if (name.length < 2 || name.length > 100 || normalizedCountry.isEmpty) {
      throw ArgumentError('Escribe el nombre y país del cliente.');
    }
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    final endUtc = DateTime.utc(end.year, end.month, end.day);
    final now = DateTime.now();
    final days = endUtc.difference(startUtc).inDays;
    if (startUtc.isBefore(DateTime.utc(now.year, now.month, now.day)) ||
        days < 1 ||
        days > 90) {
      throw ArgumentError(
        'El alquiler debe comenzar hoy o después y durar de 1 a 90 días.',
      );
    }
    final price = await pricing();
    final daily = moneyToCents(vehicle.precioDiario);
    final method = paymentMethod ?? await preferredPayment();
    final id =
        'local-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(0x100000000)}';
    final vehicleType = LicenseVehicle.fromKind(vehicle.tipo);
    if (vehicleType == null) {
      throw StateError(
        'Tipo de vehículo no compatible con el módulo de licencias.',
      );
    }
    return database.transaction(() async {
      final licenses = await driverLicenses();
      DriverLicense? selected;
      for (final license in licenses) {
        if (licenseId != null
            ? license.id == licenseId
            : license.validFor(vehicleType, startUtc, endUtc)) {
          selected = license;
          break;
        }
      }
      if (selected == null ||
          !selected.validFor(vehicleType, startUtc, endUtc)) {
        throw StateError(
          'Registra o selecciona una licencia compatible y vigente durante todo el alquiler.',
        );
      }
      approval?.validate(
        expectedTotalCents:
            daily * days + price.insuranceCents + price.serviceFeeCents,
      );
      final data = ReservationsCompanion.insert(
        approvalData: Value(
          approval == null
              ? null
              : await _cipher.encrypt(jsonEncode(approval.toJson())),
        ),
        ownerId: ownerId,
        id: id,
        invoiceId: 'FAC-$id',
        customerName: await _cipher.encrypt(name),
        country: await _cipher.encrypt(normalizedCountry),
        vehicleId: vehicle.id,
        vehicleName: vehicle.nombre,
        kind: vehicle.tipo,
        startDate: startUtc,
        endDate: endUtc,
        days: days,
        dailyRateCents: daily,
        insuranceCents: Value(price.insuranceCents),
        serviceFeeCents: Value(price.serviceFeeCents),
        totalCents: daily * days + price.insuranceCents + price.serviceFeeCents,
        companyId: company.id,
        companyName: Value(company.name),
        companyAddress: Value(company.address),
        paymentMethod: Value(method?.id),
        licenseId: Value(selected.id),
        licenseSnapshot: Value(
          await _cipher.encrypt(jsonEncode(selected.toJson())),
        ),
      );
      await database.into(database.reservations).insert(data);
      return _reservation(
        await (database.select(database.reservations)
              ..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id)))
            .getSingle(),
      );
    });
  }

  @override
  Future<SolicitudReserva> cancelReservation(String id) async {
    await _ready();
    return database.transaction(() async {
      final changed =
          await (database.update(database.reservations)..where(
                (r) =>
                    r.ownerId.equals(ownerId) &
                    r.id.equals(id) &
                    r.status.equals('request_pending'),
              ))
              .write(const ReservationsCompanion(status: Value('cancelled')));
      if (changed == 0) throw StateError('La solicitud ya no está pendiente.');
      return _reservation(
        await (database.select(database.reservations)
              ..where((r) => r.ownerId.equals(ownerId) & r.id.equals(id)))
            .getSingle(),
      );
    });
  }

  @override
  Future<String> theme() async => (await _profileRow()).theme;
  @override
  Future<void> setTheme(String theme) async {
    await _ready();
    if (!['system', 'light', 'dark'].contains(theme)) {
      throw ArgumentError('Tema no válido.');
    }
    await (database.update(database.profiles)
          ..where((p) => p.id.equals(ownerId)))
        .write(ProfilesCompanion(theme: Value(theme)));
  }

  @override
  Future<PaymentMethod?> preferredPayment() async =>
      PaymentMethod.fromId((await _profileRow()).preferredPayment);
  @override
  Future<void> setPreferredPayment(PaymentMethod? method) async {
    await _ready();
    await (database.update(database.profiles)
          ..where((p) => p.id.equals(ownerId)))
        .write(ProfilesCompanion(preferredPayment: Value(method?.id)));
  }

  @override
  Future<RentalProfile?> profile() async {
    final profile = await _profileRow();
    if (profile.privateData == null) return null;
    final data = jsonDecode(
      await _cipher.decrypt(profile.privateData!),
    ) as Map<String, dynamic>;
    final license =
        await (database.select(database.driverLicenses)
              ..where((l) => l.ownerId.equals(ownerId))
              ..orderBy([(l) => OrderingTerm.asc(l.id)])
              ..limit(1))
            .getSingleOrNull();
    if (license != null) {
      data.addAll(
        jsonDecode(await _cipher.decrypt(license.privateData))
            as Map<String, dynamic>,
      );
    }
    return profileFromJson(data);
  }

  @override
  Future<void> saveProfile(RentalProfile profile) async {
    await _ready();
    validateProfile(profile);
    final data = profileToJson(profile);
    for (final key
        in data.keys.where((k) => k.startsWith('license')).toList()) {
      data.remove(key);
    }
    final privateData = await _cipher.encrypt(jsonEncode(data));
    await database.transaction(() async {
      await (database.update(database.profiles)
            ..where((p) => p.id.equals(ownerId)))
          .write(ProfilesCompanion(privateData: Value(privateData)));
    });
  }

  @override
  Future<void> clearProfile() async {
    await _ready();
    // Forgetting customer details must not remove their registered licenses.
    await (database.update(database.profiles)
          ..where((p) => p.id.equals(ownerId)))
        .write(const ProfilesCompanion(privateData: Value(null)));
  }

  @override
  Future<List<DriverLicense>> driverLicenses() async {
    await _ready();
    final rows =
        await (database.select(database.driverLicenses)
              ..where((l) => l.ownerId.equals(ownerId))
              ..orderBy([(l) => OrderingTerm.asc(l.id)]))
            .get();
    return Future.wait(
      rows.map(
        (row) async => DriverLicense.fromJson(
          row.id,
          jsonDecode(await _cipher.decrypt(row.privateData))
              as Map<String, dynamic>,
        ),
      ),
    );
  }

  @override
  Future<DriverLicense> saveDriverLicense(DriverLicense license) async {
    await _ready();
    final normalized = license.withId(
      license.id.isEmpty
          ? 'license-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(0x100000000)}'
          : license.id,
    );
    final error = normalized.validationError();
    if (error != null) throw ArgumentError(error);
    return database.transaction(() async {
      final previous = await (database.select(
        database.driverLicenses,
      )..where((l) => l.id.equals(normalized.id))).getSingleOrNull();
      if (previous != null && previous.ownerId != ownerId) {
        throw StateError('La licencia no pertenece a esta identidad.');
      }
      for (final existing in await driverLicenses()) {
        if (existing.id != normalized.id &&
            existing.duplicateKey == normalized.duplicateKey) {
          throw StateError(
            'Esta licencia ya está registrada. Puedes editarla; una B-IIc sirve también para Moto.',
          );
        }
      }
      await database
          .into(database.driverLicenses)
          .insertOnConflictUpdate(
            DriverLicensesCompanion.insert(
              id: normalized.id,
              ownerId: ownerId,
              privateData: await _cipher.encrypt(
                jsonEncode(normalized.toJson()),
              ),
            ),
          );
      return normalized;
    });
  }

  @override
  Future<void> deleteDriverLicense(String id) async {
    await _ready();
    final changed = await (database.delete(
      database.driverLicenses,
    )..where((l) => l.ownerId.equals(ownerId) & l.id.equals(id))).go();
    if (changed == 0) throw StateError('La licencia ya no está disponible.');
  }

  @override
  Future<RentalPricing> pricing() async {
    final profile = await _profileRow();
    return RentalPricing(
      insuranceCents: profile.insuranceCents,
      serviceFeeCents: profile.serviceFeeCents,
    );
  }

  @override
  Future<void> savePricing(RentalPricing pricing) async {
    await _ready();
    if (pricing.insuranceCents < 0 || pricing.serviceFeeCents < 0) {
      throw ArgumentError('Los cargos no pueden ser negativos.');
    }
    await (database.update(
      database.profiles,
    )..where((p) => p.id.equals(ownerId))).write(
      ProfilesCompanion(
        insuranceCents: Value(pricing.insuranceCents),
        serviceFeeCents: Value(pricing.serviceFeeCents),
      ),
    );
  }

  @override
  Future<List<SupportRecord>> supportRecords() async {
    await _ready();
    final rows =
        await (database.select(database.supportRecords)
              ..where((r) => r.ownerId.equals(ownerId))
              ..orderBy([(r) => OrderingTerm.desc(r.createdAt)]))
            .get();
    return Future.wait(
      rows.map((row) async {
        final json = jsonDecode(
          await _cipher.decrypt(row.payload),
        ) as Map<String, dynamic>;
        return SupportRecord(
          id: json['id'] as String,
          kind: json['kind'] as String,
          title: json['title'] as String,
          description: json['description'] as String,
          occurredAt: DateTime.parse(json['occurredAt'] as String),
          location: json['location'] as String,
          photoNames: (json['photoNames'] as List).cast<String>(),
          status: json['status'] as String,
        );
      }),
    );
  }

  @override
  Future<void> saveSupportRecord(SupportRecord record) async {
    await _ready();
    if (!['incident', 'ticket'].contains(record.kind) ||
        record.description.trim().length < 3 ||
        record.photoNames.length > 3) {
      throw ArgumentError(
        'Revisa el reporte y adjunta como máximo tres fotos.',
      );
    }
    final payload = await _cipher.encrypt(
      jsonEncode({
        'id': record.id,
        'kind': record.kind,
        'title': record.title.trim(),
        'description': record.description.trim(),
        'occurredAt': record.occurredAt.toIso8601String(),
        'location': record.location.trim(),
        'photoNames': record.photoNames,
        'status': record.status,
      }),
    );
    await database
        .into(database.supportRecords)
        .insertOnConflictUpdate(
          SupportRecordsCompanion.insert(
            ownerId: ownerId,
            id: record.id,
            payload: payload,
          ),
        );
  }

  String _queryKey(String kind, double lat, double lng, int radius) =>
      '$kind:${lat.toStringAsFixed(4)}:${lng.toStringAsFixed(4)}:$radius';

  Future<List<RentalCompany>> _cached(
    DbCompanySearch search,
    double lat,
    double lng,
  ) async {
    final rows = await (database.select(
      database.cachedCompanies,
    )..where((c) => c.queryKey.equals(search.queryKey))).get();
    return rows
        .map(
          (c) => RentalCompany(
            id: c.id,
            name: c.name,
            address: c.address,
            latitude: c.latitude,
            longitude: c.longitude,
            distanceMeters: _distance(lat, lng, c.latitude, c.longitude),
            primaryType: c.primaryType,
          ),
        )
        .toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  }

  @override
  Future<CompanySearchResult> searchCompanies({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  }) async {
    await _ready();
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180 ||
        radiusMeters < 500 ||
        !['car', 'motorcycle'].contains(kind)) {
      throw ArgumentError('Ubicación o radio inválidos.');
    }
    final key = _queryKey(kind, latitude, longitude, radiusMeters);
    final cached = await (database.select(
      database.companySearches,
    )..where((s) => s.queryKey.equals(key))).getSingleOrNull();
    if (cached != null) {
      final companies = await _cached(cached, latitude, longitude);
      final lifetime = Duration(minutes: companies.isEmpty ? 2 : 15);
      if (DateTime.now().toUtc().difference(cached.fetchedAt.toUtc()).abs() <=
          lifetime) {
        return CompanySearchResult(
          companies: companies
              .where((c) => c.distanceMeters <= radiusMeters)
              .toList(),
          fromCache: true,
        );
      }
    }
    final recent =
        await (database.select(database.companySearches)
              ..where((s) => s.kind.equals(kind))
              ..orderBy([(s) => OrderingTerm.desc(s.fetchedAt)]))
            .get();
    for (final search in recent) {
      if (DateTime.now().toUtc().difference(search.fetchedAt.toUtc()).abs() >
              const Duration(minutes: 15) ||
          _distance(latitude, longitude, search.latitude, search.longitude) +
                  radiusMeters >
              search.radiusMeters) {
        continue;
      }
      final companies = (await _cached(
        search,
        latitude,
        longitude,
      )).where((c) => c.distanceMeters <= radiusMeters).toList();
      if (companies.isNotEmpty) {
        return CompanySearchResult(companies: companies, fromCache: true);
      }
    }
    try {
      final companies = await _companySearch.search(
        latitude: latitude,
        longitude: longitude,
        kind: kind,
        radiusMeters: radiusMeters,
      );
      await database.transaction(() async {
        await database
            .into(database.companySearches)
            .insertOnConflictUpdate(
              CompanySearchesCompanion.insert(
                queryKey: key,
                kind: kind,
                latitude: latitude,
                longitude: longitude,
                radiusMeters: radiusMeters,
                fetchedAt: DateTime.now().toUtc(),
              ),
            );
        await (database.delete(
          database.cachedCompanies,
        )..where((c) => c.queryKey.equals(key))).go();
        for (final c in companies) {
          await database
              .into(database.cachedCompanies)
              .insert(
                CachedCompaniesCompanion.insert(
                  queryKey: key,
                  id: c.id,
                  name: c.name,
                  address: c.address,
                  latitude: c.latitude,
                  longitude: c.longitude,
                  primaryType: c.primaryType,
                ),
              );
        }
        final old =
            await (database.select(database.companySearches)
                  ..where((s) => s.kind.equals(kind))
                  ..orderBy([(s) => OrderingTerm.desc(s.fetchedAt)])
                  ..limit(1000000, offset: 20))
                .get();
        for (final search in old) {
          await (database.delete(
            database.companySearches,
          )..where((s) => s.queryKey.equals(search.queryKey))).go();
        }
      });
      return CompanySearchResult(companies: companies, fromCache: false);
    } on Exception catch (error) {
      final searches =
          await (database.select(database.companySearches)
                ..where((s) => s.kind.equals(kind))
                ..orderBy([(s) => OrderingTerm.desc(s.fetchedAt)]))
              .get();
      DbCompanySearch? best;
      var distance = double.infinity;
      for (final s in searches) {
        final current = _distance(latitude, longitude, s.latitude, s.longitude);
        if (current <= min(s.radiusMeters, radiusMeters) &&
            current < distance) {
          best = s;
          distance = current;
        }
      }
      final companies = best == null
          ? <RentalCompany>[]
          : (await _cached(
              best,
              latitude,
              longitude,
            )).where((c) => c.distanceMeters <= radiusMeters).toList();
      return CompanySearchResult(
        companies: companies,
        fromCache: true,
        notice: companies.isNotEmpty
            ? 'No se pudo actualizar la búsqueda. Mostramos los locales guardados anteriormente.'
            : error is OsmSearchException
            ? error.message
            : 'No se pudo buscar locales. Revisa tu conexión.',
      );
    }
  }

  double _distance(double lat1, double lng1, double lat2, double lng2) {
    final dLat = (lat2 - lat1) * pi / 180, dLng = (lng2 - lng1) * pi / 180;
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) *
            cos(lat2 * pi / 180) *
            sin(dLng / 2) *
            sin(dLng / 2);
    return 6371000 * 2 * atan2(sqrt(a), sqrt(max(0, 1 - a)));
  }

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _closed = true;
    try {
      await _initialization;
    } catch (_) {
      /* Preserve the original startup error. */
    }
    _companySearch.close();
    await _database?.close();
  }
}

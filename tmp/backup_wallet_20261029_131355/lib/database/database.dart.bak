import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tables/company_cache.dart';
import 'tables/driver_licenses.dart';
import 'tables/favorites.dart';
import 'tables/profiles.dart';
import 'tables/reservations.dart';
import 'tables/support_records.dart';
import 'tables/vehicles.dart';
import 'tables/local_migrations.dart';

export 'tables/company_cache.dart';
export 'tables/driver_licenses.dart';
export 'tables/favorites.dart';
export 'tables/profiles.dart';
export 'tables/reservations.dart';
export 'tables/support_records.dart';
export 'tables/vehicles.dart';
export 'tables/local_migrations.dart';

part 'database.g.dart';

/// Active local storage. The old sqflite file is imported separately, read-only.
@DriftDatabase(
  tables: [
    Profiles,
    Vehicles,
    Reservations,
    Favorites,
    DriverLicenses,
    SupportRecords,
    CompanySearches,
    CachedCompanies,
    LocalMigrations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 4) await m.addColumn(reservations, reservations.approvalData);
      if (from < 2) await m.createTable(localMigrations);
      if (from < 3) {
        await customStatement(
          'ALTER TABLE driver_licenses RENAME TO driver_licenses_v2',
        );
        await m.createTable(driverLicenses);
        await customStatement(
          "INSERT INTO driver_licenses (id, owner_id, private_data) SELECT 'legacy-' || owner_id, owner_id, private_data FROM driver_licenses_v2",
        );
        await customStatement('DROP TABLE driver_licenses_v2');
        await m.addColumn(reservations, reservations.licenseId);
        await m.addColumn(reservations, reservations.licenseSnapshot);
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(
    // Separate file: never open the old version-3 sqflite file with schema 1.
    name: 'alquiler_drift',
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.dart.js'),
      onResult: requirePersistentWebStorage,
    ),
  );
}

void requirePersistentWebStorage(WasmDatabaseResult result) {
  if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
    unawaited(result.resolvedExecutor.close());
    throw StateError(
      'El navegador no permite guardar la base local. Usa una ventana normal y habilita los datos del sitio.',
    );
  }
}

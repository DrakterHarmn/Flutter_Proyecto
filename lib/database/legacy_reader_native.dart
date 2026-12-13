import 'dart:io';

import 'package:sqflite/sqflite.dart';

import 'legacy_snapshot.dart';

Future<LegacySnapshot?> readLegacyDatabase() async {
  if (!Platform.isAndroid) return null;
  return readLegacyDatabaseAt(
    '${await getDatabasesPath()}${Platform.pathSeparator}renta_autos.db',
  );
}

Future<LegacySnapshot?> readLegacyDatabaseAt(String path) async {
  if (!await File(path).exists()) return null;
  final source = await openDatabase(
    path,
    readOnly: true,
    singleInstance: false,
  );
  try {
    final version = await source.getVersion();
    if (version < 1 || version > 3) {
      throw StateError('Versión de SQLite anterior no compatible: $version.');
    }
    return await source.transaction((transaction) async {
      final names = (await transaction.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      )).map((row) => row['name']).toSet();
      final requiredTables = {
        'vehicles',
        'favorites',
        'reservations',
        'profile',
        'app_settings',
        'company_searches',
        'cached_companies',
        if (version >= 3) 'support_records',
      };
      if (!names.containsAll(requiredTables)) {
        throw StateError(
          'La base anterior tiene un esquema incompleto; no se importaron datos.',
        );
      }
      final tables = <String, List<Map<String, Object?>>>{};
      for (final table in [
        'vehicles',
        'favorites',
        'reservations',
        'profile',
        'support_records',
        'app_settings',
        'company_searches',
        'cached_companies',
      ]) {
        if (names.contains(table)) {
          tables[table] = await transaction.query(table);
        }
      }
      return LegacySnapshot(tables);
    });
  } finally {
    await source.close();
  }
}

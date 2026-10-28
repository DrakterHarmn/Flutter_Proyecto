import 'dart:convert';

import 'package:drift/drift.dart';

import '../services/local_data_cipher.dart';
import '../services/rental_profile_codec.dart';
import 'database.dart';
import 'legacy_snapshot.dart';

const legacyImportId = 'sqflite-to-drift:guest:v1';

int moneyToCents(Object? value) {
  if (value is! num || !value.isFinite || value < 0) {
    throw const FormatException('Importe local inválido.');
  }
  return (value * 100).round();
}

Future<void> insertLocalRow(
  AppDatabase db,
  String table,
  Map<String, Object?> row, {
  bool ignore = false,
}) => db.customStatement(
  'INSERT ${ignore ? 'OR IGNORE ' : ''}INTO $table (${row.keys.join(', ')}) '
  'VALUES (${List.filled(row.length, '?').join(', ')})',
  row.values.toList(),
);

int sqlDate(Object? value) =>
    DateTime.parse(value! as String).millisecondsSinceEpoch ~/ 1000;

/// Called inside the same transaction as the marker, so failures roll back all rows.
Future<void> importLegacyRows(
  AppDatabase db,
  LegacySnapshot source,
  LocalDataCipher cipher,
) async {
  Future<String> encrypted(Object? value) async {
    final text = value! as String;
    if (text.startsWith('enc:v1:')) {
      // Authenticate existing ciphertext before committing the import marker.
      await cipher.decrypt(text);
      return text;
    }
    return cipher.encrypt(text);
  }

  for (final row in source.rows('vehicles')) {
    final values = Map<String, Object?>.from(row);
    values['daily_rate_cents'] = moneyToCents(values.remove('daily_rate'));
    await insertLocalRow(db, 'vehicles', values);
  }

  final settings = {
    for (final row in source.rows('app_settings')) row['key']: row['value'],
  };
  int fee(String key) {
    final value = settings[key];
    if (value == null) return 0;
    final cents = int.tryParse(value as String);
    if (cents == null || cents < 0) {
      throw FormatException('Cargo anterior inválido: $key.');
    }
    return cents;
  }

  await (db.update(db.profiles)..where((p) => p.id.equals('guest'))).write(
    ProfilesCompanion(
      theme: Value(settings['theme'] as String? ?? 'system'),
      insuranceCents: Value(fee('insurance_cents')),
      serviceFeeCents: Value(fee('service_fee_cents')),
    ),
  );

  final profiles = source.rows('profile');
  if (profiles.length > 1) {
    throw StateError('Hay más de un perfil local anterior.');
  }
  if (profiles.isNotEmpty) {
    final row = profiles.single;
    final payload = row['private_data'] as String?;
    final json = payload == null || payload.isEmpty
        ? <String, dynamic>{'name': row['name'], 'country': row['country']}
        : jsonDecode(await cipher.decrypt(payload)) as Map<String, dynamic>;
    final license = <String, dynamic>{};
    profileFromJson(
      json,
    ); // Check that the old fields can still be read by the model.
    for (final key
        in json.keys.where((key) => key.startsWith('license')).toList()) {
      license[key] = json.remove(key);
    }
    await (db.update(db.profiles)..where((p) => p.id.equals('guest'))).write(
      ProfilesCompanion(
        privateData: Value(await cipher.encrypt(jsonEncode(json))),
      ),
    );
    if (license.values.any((value) => value != null && value != '')) {
      await db
          .into(db.driverLicenses)
          .insert(
            DriverLicensesCompanion.insert(
              id: 'legacy-guest',
              ownerId: 'guest',
              privateData: await cipher.encrypt(jsonEncode(license)),
            ),
          );
    }
  }

  for (final row in source.rows('reservations')) {
    final values = Map<String, Object?>.from(row);
    final id = values['id'];
    final days = values['days'] as int;
    final start = DateTime.parse(values.remove('start')! as String);
    final end = DateTime.parse(values.remove('end')! as String);
    final calendarDays = DateTime.utc(
      end.year,
      end.month,
      end.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    if (days != calendarDays || days < 1 || days > 90) {
      throw StateError('Fechas o duración incoherentes en la solicitud $id.');
    }
    values['owner_id'] = 'guest';
    values['start_date'] = start.millisecondsSinceEpoch ~/ 1000;
    values['end_date'] = end.millisecondsSinceEpoch ~/ 1000;
    values['daily_rate_cents'] = moneyToCents(values.remove('daily_rate'));
    values['insurance_cents'] = moneyToCents(values.remove('insurance'));
    values['service_fee_cents'] = moneyToCents(values.remove('service_fee'));
    values['total_cents'] = moneyToCents(values.remove('estimate'));
    final expected =
        (values['daily_rate_cents']! as int) * days +
        (values['insurance_cents']! as int) +
        (values['service_fee_cents']! as int);
    if (expected != values['total_cents']) {
      throw StateError(
        'Importes incoherentes en la solicitud $id; no se recalculó el historial.',
      );
    }
    values['customer_name'] = await encrypted(values['customer_name']);
    values['country'] = await encrypted(values['country']);
    values['created_at'] = sqlDate(values['created_at']);
    await insertLocalRow(db, 'reservations', values);
  }
  for (final row in source.rows('favorites')) {
    await insertLocalRow(db, 'favorites', {
      ...row,
      'owner_id': 'guest',
      'created_at': sqlDate(row['created_at']),
    });
  }
  for (final row in source.rows('support_records')) {
    final stored = row['payload']! as String;
    final json = jsonDecode(
      stored.startsWith('enc:v1:') ? await cipher.decrypt(stored) : stored,
    ) as Map<String, dynamic>;
    if (json['id'] != row['id'] ||
        ![
          'id',
          'kind',
          'title',
          'description',
          'location',
          'status',
          'occurredAt',
        ].every((key) => json[key] is String) ||
        json['photoNames'] is! List ||
        !(json['photoNames'] as List).every((value) => value is String)) {
      throw FormatException('Reporte anterior incoherente: ${row['id']}.');
    }
    DateTime.parse(json['occurredAt'] as String);
    await insertLocalRow(db, 'support_records', {
      ...row,
      'owner_id': 'guest',
      'payload': await encrypted(row['payload']),
      'created_at': sqlDate(row['created_at']),
    });
  }
  for (final row in source.rows('company_searches')) {
    await insertLocalRow(db, 'company_searches', {
      ...row,
      'fetched_at': sqlDate(row['fetched_at']),
    });
  }
  for (final row in source.rows('cached_companies')) {
    await insertLocalRow(db, 'cached_companies', row);
  }
}

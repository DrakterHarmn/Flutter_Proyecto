import 'dart:io';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> seed(AppDatabase db) async {
  await db.customStatement(
    "INSERT INTO profiles (id) VALUES ('guest'), ('user:ana')",
  );
  await db.customStatement('''
    INSERT INTO vehicles
      (id, name, brand, category, kind, daily_rate_cents, image, transmission, seats, fuel, sort_order)
    VALUES ('car-corolla', 'Toyota Corolla', 'Toyota', 'Sedan', 'car', 14000,
            'assets/autos/corolla.jpg', 'Automatic', 5, 'Gasoline', 0)
  ''');
}

Future<void> reserve(AppDatabase db, String owner) => db.customStatement(
  '''
  INSERT INTO reservations
    (owner_id, id, invoice_id, customer_name, country, vehicle_id, vehicle_name,
     kind, start_date, end_date, days, daily_rate_cents, insurance_cents,
     service_fee_cents, total_cents, company_id, company_name, company_address)
  VALUES (?, 'local-original', 'FAC-original', 'enc:v1:customer', 'enc:v1:country',
          'car-corolla', 'Toyota Corolla', 'car', 100, 200, 2, 14000, 350, 225,
          28575, 'node/123', 'Local de prueba', 'Lima')
''',
  [owner],
);

void main() {
  group('constraints', () {
    late AppDatabase db;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await seed(db);
    });
    tearDown(() => db.close());

    test(
      'favorites are unique per owner and reject missing references',
      () async {
        for (final owner in ['guest', 'user:ana']) {
          await db.customStatement(
            'INSERT INTO favorites (owner_id, vehicle_id) VALUES (?, ?)',
            [owner, 'car-corolla'],
          );
        }
        await expectLater(
          db.customStatement(
            "INSERT INTO favorites (owner_id, vehicle_id) VALUES ('guest', 'car-corolla')",
          ),
          throwsException,
        );
        await expectLater(
          db.customStatement(
            "INSERT INTO favorites (owner_id, vehicle_id) VALUES ('missing', 'car-corolla')",
          ),
          throwsException,
        );
        await expectLater(
          db.customStatement(
            "INSERT INTO favorites (owner_id, vehicle_id) VALUES ('guest', 'missing')",
          ),
          throwsException,
        );
        expect(await db.select(db.favorites).get(), hasLength(2));
      },
    );

    test('reservation retains invoice, company and integer amounts per identity', () async {
      await reserve(db, 'guest');
      await reserve(db, 'user:ana');
      await expectLater(reserve(db, 'guest'), throwsException);
      await db.customStatement('UPDATE vehicles SET daily_rate_cents = 18000');
      final rows = await db.select(db.reservations).get();
      expect(rows, hasLength(2));
      final row = rows.first;
      expect(row.id, 'local-original');
      expect(row.invoiceId, 'FAC-original');
      expect(row.dailyRateCents, 14000);
      expect(row.insuranceCents, 350);
      expect(row.serviceFeeCents, 225);
      expect(row.totalCents, 28575);
      expect(row.companyId, 'node/123');
      expect(row.companyAddress, 'Lima');
      expect(row.status, 'request_pending');
      expect(row.paymentMethod, isNull);
      for (final method in ['visa', 'yape', 'plin', 'cash']) {
        await db.customStatement('UPDATE reservations SET payment_method = ?', [
          method,
        ]);
      }
      await expectLater(
        db.customStatement("UPDATE reservations SET payment_method = 'other'"),
        throwsException,
      );
      await expectLater(
        db.customStatement('UPDATE reservations SET end_date = start_date'),
        throwsException,
      );
      await expectLater(
        db.customStatement('UPDATE reservations SET insurance_cents = -1'),
        throwsException,
      );
      await expectLater(
        db.customStatement('DELETE FROM vehicles'),
        throwsException,
      );
      await db.customStatement(
        "UPDATE reservations SET status = 'cancelled' WHERE owner_id = 'guest'",
      );
      final ana = await (db.select(
        db.reservations,
      )..where((r) => r.ownerId.equals('user:ana'))).getSingle();
      expect(ana.status, 'request_pending');
    });

    test(
      'personal fields keep encrypted envelopes and licenses belong to owners',
      () async {
        await expectLater(
          db.customStatement(
            "UPDATE profiles SET private_data = 'Nombre privado'",
          ),
          throwsException,
        );
        await db.customStatement(
          "UPDATE profiles SET private_data = 'enc:v1:profile' WHERE id = 'guest'",
        );
        await db.customStatement(
          "INSERT INTO driver_licenses VALUES ('license-1', 'guest', 'enc:v1:license')",
        );
        await expectLater(
          db.customStatement(
            "INSERT INTO driver_licenses VALUES ('license-1', 'guest', 'enc:v1:duplicate')",
          ),
          throwsException,
        );
        await expectLater(
          db.customStatement(
            "INSERT INTO driver_licenses VALUES ('license-2', 'user:ana', 'Numero sin cifrar')",
          ),
          throwsException,
        );
        await db.customStatement(
          "INSERT INTO support_records (owner_id, id, payload) VALUES ('guest', 'ticket-1', 'enc:v1:report')",
        );
        await db.customStatement("DELETE FROM profiles WHERE id = 'guest'");
        expect(await db.select(db.driverLicenses).get(), isEmpty);
        expect(await db.select(db.supportRecords).get(), isEmpty);
      },
    );

    test(
      'company cache requires a search and cascades expired searches',
      () async {
        await db.customStatement(
          "INSERT INTO company_searches VALUES ('car:lima', 'car', -12.121, -77.03, 3000, 100)",
        );
        await db.customStatement(
          "INSERT INTO cached_companies VALUES ('car:lima', 'node/123', 'Local', 'Lima', -12.121, -77.03, 'car_rental')",
        );
        await expectLater(
          db.customStatement(
            "INSERT INTO cached_companies VALUES ('missing', 'node/456', 'Local', 'Lima', -12.121, -77.03, 'car_rental')",
          ),
          throwsException,
        );
        await db.customStatement('DELETE FROM company_searches');
        expect(await db.select(db.cachedCompanies).get(), isEmpty);
      },
    );
  });

  test(
    'schema 1 upgrades to 4 without losing existing profile preferences',
    () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute(
              File('test/fixtures/drift_schema_v1.sql').readAsStringSync(),
            );
            sqlite.execute(
              "INSERT INTO profiles (id, theme, insurance_cents) VALUES ('guest', 'dark', 350)",
            );
          },
        ),
      );
      try {
        final profile = await database.select(database.profiles).getSingle();
        expect(profile.theme, 'dark');
        expect(profile.insuranceCents, 350);
        expect(await database.select(database.localMigrations).get(), isEmpty);
        expect(
          (await database.customSelect('PRAGMA user_version').getSingle())
              .read<int>('user_version'),
          4,
        );
      } finally {
        await database.close();
      }
    },
  );

  test('schema 2 preserves encrypted old licenses and existing reservations', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (sqlite) {
          sqlite.execute(
            File('test/fixtures/drift_schema_v2.sql').readAsStringSync(),
          );
          sqlite.execute("INSERT INTO profiles (id) VALUES ('guest')");
          sqlite.execute(
            "INSERT INTO driver_licenses VALUES ('guest', 'enc:v1:unchanged')",
          );
          sqlite.execute(
            "INSERT INTO local_migrations VALUES ('sqflite-to-drift:guest:v1', 100)",
          );
          sqlite.execute(
            "INSERT INTO vehicles (id,name,brand,category,kind,daily_rate_cents,image,transmission,seats,fuel,sort_order) VALUES ('car-corolla','Corolla','Toyota','Sedan','car',14000,'car.jpg','Manual',5,'Gasoline',0)",
          );
          sqlite.execute(
            "INSERT INTO reservations (owner_id,id,invoice_id,customer_name,country,vehicle_id,vehicle_name,kind,start_date,end_date,days,daily_rate_cents,total_cents,company_id) VALUES ('guest','old','FAC-old','enc:v1:name','enc:v1:country','car-corolla','Corolla','car',100,200,2,14000,28000,'node/123')",
          );
        },
      ),
    );
    try {
      final license = await database
          .select(database.driverLicenses)
          .getSingle();
      expect(license.id, 'legacy-guest');
      expect(license.privateData, 'enc:v1:unchanged');
      final booking = await database.select(database.reservations).getSingle();
      expect(booking.id, 'old');
      expect(booking.licenseId, isNull);
      expect(booking.licenseSnapshot, isNull);
      expect(
        await database.select(database.localMigrations).get(),
        hasLength(1),
      );
      await database.customStatement(
        "INSERT INTO driver_licenses VALUES ('second', 'guest', 'enc:v1:second')",
      );
      expect(
        await database.select(database.driverLicenses).get(),
        hasLength(2),
      );
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    } finally {
      await database.close();
    }
  });

  test('SQLite data and schema survive closing and reopening a file', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alquiler-drift-test-',
    );
    final file = File('${directory.path}${Platform.pathSeparator}check.sqlite');
    var persistent = AppDatabase(NativeDatabase(file));
    try {
      await seed(persistent);
      await reserve(persistent, 'guest');
      await persistent.close();
      persistent = AppDatabase(NativeDatabase(file));
      final restored = await persistent
          .select(persistent.reservations)
          .getSingle();
      expect(restored.totalCents, 28575);
      expect(restored.invoiceId, 'FAC-original');
      expect(persistent.schemaVersion, 4);
    } finally {
      await persistent.close();
      for (final entry in await directory.list().toList()) {
        await entry.delete();
      }
      await directory.delete();
    }
  });
}

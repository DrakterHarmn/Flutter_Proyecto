import 'package:image/image.dart' as img;
import 'package:alquiler_vehiculos/services/profile_photo.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/cloud_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/services/account_cloud_store.dart';
import 'package:alquiler_vehiculos/services/local_data_cipher.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';

import 'driver_licenses_test.dart' show document;
import 'drift_repository_test.dart' show day;

Map<String, dynamic> clone(Map<String, dynamic> v) =>
    jsonDecode(jsonEncode(v)) as Map<String, dynamic>;

class DeviceCipher implements LocalDataCipher {
  DeviceCipher(this.key);
  final String key;
  @override
  Future<String> encrypt(String value) async =>
      'enc:v1:$key:${base64Encode(utf8.encode(value))}';
  @override
  Future<String> decrypt(String value) async {
    if (!value.startsWith('enc:v1:$key:')) throw StateError('Wrong device key');
    return utf8.decode(base64Decode(value.substring('enc:v1:$key:'.length)));
  }
}

class MemoryCloud implements AccountCloudStore {
  AccountCopy? copy;
  bool offline = false, conflict = false, failWrite = false;
  int reads = 0;
  @override
  Future<AccountCopy?> read() async {
    reads++;
    if (offline) throw StateError('offline');
    return copy == null ? null : AccountCopy(copy!.revision, clone(copy!.data));
  }

  @override
  Future<void> write(Map<String, dynamic> data, int expected) async {
    if (failWrite || offline) throw StateError('not saved');
    if (conflict || (copy?.revision ?? 0) != expected) throw AccountConflict();
    copy = AccountCopy(expected + 1, clone(data));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  CloudRentalRepository device(String owner, String key, MemoryCloud cloud) =>
      CloudRentalRepository(
        local: DriftRentalRepository(
          database: AppDatabase(NativeDatabase.memory()),
          ownerId: owner,
          seedVerifiedFleet: true,
          cipher: DeviceCipher(key),
          legacyLoader: () async => null,
        ),
        cloud: cloud,
      );
  test('account moves between devices with different encryption keys, preserving approvals and private methods', () async {
    final store = MemoryCloud();
    final a = device('ana', 'phone', store),
        b = device('ana', 'browser', store),
        other = device('luis', 'other', MemoryCloud());
    try {
      await a.initialize([]);
      final photo = await ProfilePhoto.prepare(
        img.encodePng(img.Image(width: 16, height: 16)),
      );
      await a.saveProfile(
        RentalProfile(name: 'Ana Pérez', country: 'Perú', avatarData: photo),
      );
      await a.saveRegisteredPayment(
        const RegisteredPayment(method: PaymentMethod.cash),
      );
      final license = await a.saveDriverLicense(
        document(id: 'license:ana', category: 'A-I'),
      );
      final model = (await a.vehicles()).first;
      final branch = (await a.companyCatalog()).singleWhere(
        (c) => c.id == model.branchId,
      );
      final saved = await a.createReservation(
        vehicle: model,
        start: day(2),
        end: day(4),
        company: branch.asPickup('car'),
        customerName: 'Ana Pérez',
        country: 'Perú',
        paymentMethod: PaymentMethod.cash,
        registeredPayment: const RegisteredPayment(method: PaymentMethod.cash),
        licenseId: license.id,
        approval: ReservationApproval(
          acceptedAt: DateTime.now().toUtc(),
          totalCents: (model.rateForDays(2) * 200).round(),
        ),
      );
      await a.setFavorite(model.id, true);
      await a.setLanguage('en');
      await b.initialize([]);
      await other.initialize([]);
      expect((await b.profile())!.name, 'Ana Pérez');
      expect(await b.language(), 'en');
      expect(await other.language(), 'es');
      expect((await b.profile())!.avatarData, photo);
      expect(await b.favorites(), contains(model.id));
      expect((await b.driverLicenses()).single.id, license.id);
      expect((await b.registeredPayments()).single.method, PaymentMethod.cash);
      final restored = (await b.reservations()).single;
      expect(restored.id, saved.id);
      expect(restored.approval!.totalCents, saved.approval!.totalCents);
      expect(restored.cliente, 'Ana Pérez');
      await a.cancelReservation(saved.id);
      await b.synchronize();
      expect((await b.reservations()).single.estado, 'cancelled');
      expect(restored.currency, saved.currency);
      expect(await other.reservations(), isEmpty);
      expect(await other.favorites(), isEmpty);
      final raw = await b.local.database
          .customSelect('SELECT customer_name FROM reservations')
          .getSingle();
      expect(raw.data['customer_name'], startsWith('enc:v1:browser:'));
      expect(
        await b.local.database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    } finally {
      await a.close();
      await b.close();
      await other.close();
    }
  });
  test('stale devices pull latest changes and conflicts or network failures do not leave false local saves', () async {
    final cloud = MemoryCloud();
    final a = device('ana', 'a', cloud), b = device('ana', 'b', cloud);
    try {
      await a.initialize([]);
      await b.initialize([]);
      await a.saveProfile(
        const RentalProfile(name: 'Ana actualizada', country: 'Perú'),
      );
      await b.setTheme('dark');
      await a.synchronize();
      expect(await a.theme(), 'dark');
      expect((await b.profile())!.name, 'Ana actualizada');
      cloud.conflict = true;
      await expectLater(
        a.saveProfile(const RentalProfile(name: 'No guardar', country: 'Perú')),
        throwsA(isA<AccountConflict>()),
      );
      expect((await a.profile())!.name, 'Ana actualizada');
      cloud.conflict = false;
      cloud.failWrite = true;
      await expectLater(a.setTheme('light'), throwsStateError);
      expect(await a.theme(), 'dark');
      cloud.failWrite = false;
      cloud.offline = true;
      await expectLater(a.clearProfile(), throwsStateError);
      expect((await a.profile())!.name, 'Ana actualizada');
    } finally {
      await a.close();
      await b.close();
    }
  });
  test(
    'portable imports reject another owner and unknown columns atomically',
    () async {
      final a = device('ana', 'a', MemoryCloud());
      try {
        await a.initialize([]);
        await a.saveProfile(
          const RentalProfile(name: 'Ana original', country: 'Perú'),
        );
        final data = await a.local.exportAccount();
        final wrong = clone(data)..['ownerId'] = 'luis';
        await expectLater(a.local.importAccount(wrong), throwsStateError);
        final invalid = clone(data);
        (invalid['tables']['profiles'][0] as Map)['unexpected_column'] = 'bad';
        await expectLater(a.local.importAccount(invalid), throwsStateError);
        expect((await a.profile())!.name, 'Ana original');
      } finally {
        await a.close();
      }
    },
  );
  test(
    'saving several changes does not download the account each time',
    () async {
      final cloud = MemoryCloud();
      final a = device('ana', 'a', cloud);
      try {
        await a.initialize([]);
        final readsAfterStart = cloud.reads;
        await a.setTheme('dark');
        await a.setLanguage('en');
        await a.saveProfile(const RentalProfile(name: 'Ana', country: 'Perú'));
        expect(
          cloud.reads,
          readsAfterStart,
          reason: 'known revision is reused',
        );
        expect(cloud.copy!.revision, 4);
        expect(await a.theme(), 'dark');
      } finally {
        await a.close();
      }
    },
  );

  test('theme changes instantly and reverts when it cannot be saved', () async {
    final cloud = MemoryCloud();
    final repo = device('ana', 'a', cloud);
    final app = AppController(repository: repo);
    try {
      await app.inicializar();
      cloud.failWrite = true;
      final saving = app.changeTheme('dark');
      expect(app.themeMode, 'dark', reason: 'UI updates before the network');
      await saving;
      expect(app.themeMode, 'system');
      expect(app.error, isNotNull);
      expect(await repo.theme(), 'system');
    } finally {
      app.dispose();
      await repo.close();
    }
  });
}

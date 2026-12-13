import 'dart:convert';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/models/driver_license.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drift_repository_test.dart' show TestCipher, company, day;

DriverLicense document({
  String id = '',
  String category = 'A-I',
  String number = 'Q12345678',
  String issuer = 'MTC',
  int expiry = 100,
}) => DriverLicense(
  id: id,
  number: number,
  category: category,
  issuer: issuer,
  issuedAt: day(-365),
  expiresAt: day(expiry),
);

void main() {
  test(
    'las categorías incluyen las clases de vehículos particulares adecuadas',
    () {
      for (final category in LicenseVehicle.car.categories) {
        expect(document(category: category).covers(LicenseVehicle.car), true);
        expect(
          document(category: category).covers(LicenseVehicle.motorcycle),
          false,
        );
      }
      expect(
        document(category: 'B-IIb').covers(LicenseVehicle.motorcycle),
        true,
      );
      expect(
        document(category: 'B-IIb').covers(LicenseVehicle.mototaxi),
        false,
      );
      expect(
        document(category: 'B-IIc').covers(LicenseVehicle.motorcycle),
        true,
      );
      expect(document(category: 'B-IIc').covers(LicenseVehicle.mototaxi), true);
      expect(
        document(category: 'B-IIa').covers(LicenseVehicle.motorcycle),
        false,
      );
    },
  );
  test('la vigencia incluye el día de devolución y exige fechas completas y coherentes', () {
    expect(
      document(expiry: 3).validFor(LicenseVehicle.car, day(1), day(3)),
      true,
    );
    expect(
      document(expiry: 2).validFor(LicenseVehicle.car, day(1), day(3)),
      false,
    );
    expect(document(issuer: '').validationError(), isNotNull);
    expect(
      DriverLicense(
        number: '1234',
        category: 'A-I',
        issuer: 'MTC',
        issuedAt: day(1),
        expiresAt: day(3),
      ).validationError(),
      contains('emisión'),
    );
    expect(
      DriverLicense(
        number: '1234',
        category: 'A-I',
        issuer: 'MTC',
        issuedAt: null,
        expiresAt: null,
      ).validationError(),
      contains('fechas'),
    );
    expect(
      DriverLicense(
        number: '1234',
        category: 'A-I',
        issuer: 'MTC',
        issuedAt: day(-1),
        expiresAt: day(-2),
      ).validationError(),
      contains('posterior'),
    );
  });
  test(
    'normalizar, enmascarar y serializar no incluye fotos de la licencia',
    () {
      final license = document(
        category: ' b-iic ',
        number: ' q12345678 ',
      ).withId('one');
      expect(license.category, 'B-IIc');
      expect(license.number, 'Q12345678');
      expect(license.maskedNumber, '*****5678');
      expect(license.toJson()['verificationStatus'], 'pendingReview');
      expect(jsonEncode(license.toJson()), isNot(contains('Path')));
      expect(jsonEncode(license.toJson()), isNot(contains('photo')));
    },
  );
  group('licencias registradas', () {
    late DriftRentalRepository repo;
    setUp(() async {
      repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      await repo.initialize(AppController.catalogoDemo);
    });
    tearDown(() => repo.close());
    test('varios documentos cifrados sobreviven a cambios del perfil y al borrar los datos del cliente', () async {
      await repo.saveDriverLicense(document());
      await repo.saveDriverLicense(
        document(category: 'B-IIc', issuer: 'Municipalidad de Lima'),
      );
      expect(await repo.driverLicenses(), hasLength(2));
      for (final row
          in await repo.database.select(repo.database.driverLicenses).get()) {
        expect(row.privateData, startsWith('enc:v1:'));
        expect(row.privateData, isNot(contains('Q12345678')));
      }
      await repo.saveProfile(const RentalProfile(name: 'Ana', country: 'Perú'));
      await repo.clearProfile();
      expect(await repo.profile(), isNull);
      expect(await repo.driverLicenses(), hasLength(2));
    });
    test(
      'el mismo documento no se puede agregar otra vez con otra categoría',
      () async {
        await repo.saveDriverLicense(
          document(category: 'B-IIc', issuer: 'Municipalidad de Lima'),
        );
        await expectLater(
          repo.saveDriverLicense(
            document(
              category: 'B-IIb',
              issuer: ' MUNICIPALIDAD  DE LIMA ',
              number: 'q12345678',
            ),
          ),
          throwsStateError,
        );
        expect(await repo.driverLicenses(), hasLength(1));
      },
    );
    test('un usuario no puede leer, sobrescribir, borrar ni reservar con el documento de otro', () async {
      final license = await repo.saveDriverLicense(document());
      final other = DriftRentalRepository(
        database: repo.database,
        ownerId: 'user:other',
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      await other.initialize(AppController.catalogoDemo);
      expect(await other.driverLicenses(), isEmpty);
      await expectLater(
        other.saveDriverLicense(document(id: license.id)),
        throwsStateError,
      );
      await expectLater(
        other.deleteDriverLicense(license.id),
        throwsStateError,
      );
      await expectLater(
        other.createReservation(
          vehicle: AppController.catalogoDemo.first,
          start: day(1),
          end: day(3),
          company: company,
          customerName: 'Ana',
          country: 'Perú',
          licenseId: license.id,
        ),
        throwsStateError,
      );
      expect(await repo.driverLicenses(), hasLength(1));
    });
    test(
      'la reserva rechaza documentos faltantes, incompatibles y vencidos',
      () async {
        Future<void> book([String? id]) async {
          await repo.createReservation(
            vehicle: AppController.catalogoDemo.first,
            start: day(1),
            end: day(3),
            company: company,
            customerName: 'Ana',
            country: 'Perú',
            licenseId: id,
          );
        }

        await expectLater(book(), throwsStateError);
        final moto = await repo.saveDriverLicense(document(category: 'B-IIb'));
        await expectLater(book(moto.id), throwsStateError);
        final short = await repo.saveDriverLicense(
          document(number: 'Q87654321', expiry: 2),
        );
        await expectLater(book(short.id), throwsStateError);
        final expired = await repo.saveDriverLicense(
          document(number: 'Q11111111', expiry: -1),
        );
        await expectLater(book(expired.id), throwsStateError);
        expect(await repo.reservations(), isEmpty);
      },
    );
    test('los datos de la reserva siguen cifrados e intactos al editar o borrar la licencia', () async {
      final license = await repo.saveDriverLicense(document(expiry: 3));
      final booking = await repo.createReservation(
        vehicle: AppController.catalogoDemo.first,
        start: day(1),
        end: day(3),
        company: company,
        customerName: 'Ana',
        country: 'Perú',
        licenseId: license.id,
      );
      expect(booking.driverLicense!.number, license.number);
      final row = await repo.database
          .select(repo.database.reservations)
          .getSingle();
      expect(row.licenseSnapshot, startsWith('enc:v1:'));
      expect(row.licenseSnapshot, isNot(contains(license.number)));
      await repo.saveDriverLicense(
        document(id: license.id, number: 'Q99999999'),
      );
      await repo.deleteDriverLicense(license.id);
      expect(await repo.driverLicenses(), isEmpty);
      final restored = (await repo.reservations()).single;
      expect(restored.driverLicense!.number, 'Q12345678');
      expect(restored.driverLicense!.expiresAt, DriverLicense.date(day(3)));
    });
  });
}

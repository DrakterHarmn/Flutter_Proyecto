import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/services/profile_validators.dart';

void main() {
  group('ProfileValidators', () {
    test('accepts only an eight digit DNI and alphanumeric passport', () {
      expect(ProfileValidators.isValidDocument('DNI', '12345678'), isTrue);
      expect(ProfileValidators.isValidDocument('DNI', '1234567'), isFalse);
      expect(
        ProfileValidators.isValidDocument('Pasaporte', 'AB123456'),
        isTrue,
      );
      expect(
        ProfileValidators.isValidDocument('Pasaporte', 'ABC-123'),
        isFalse,
      );
    });

    test('masks all but two leading and trailing characters', () {
      expect(ProfileValidators.maskDocument('12345678'), '12****78');
    });
  });

  group('LicenseValidity', () {
    final today = DateTime(2026, 10, 6);
    test('classifies missing, valid, expiring, and expired licenses', () {
      expect(LicenseValidity.status(null, today: today), LicenseStatus.missing);
      expect(
        LicenseValidity.status(DateTime(2027, 1, 1), today: today),
        LicenseStatus.valid,
      );
      expect(
        LicenseValidity.status(DateTime(2026, 10, 30), today: today),
        LicenseStatus.expiringSoon,
      );
      expect(
        LicenseValidity.status(DateTime(2026, 10, 5), today: today),
        LicenseStatus.expired,
      );
    });

    test('warns when license expires before reservation end', () {
      expect(
        LicenseValidity.expiresBeforeReservation(
          DateTime(2026, 10, 20),
          DateTime(2026, 10, 21),
        ),
        isTrue,
      );
      expect(
        LicenseValidity.expiresBeforeReservation(
          DateTime(2026, 10, 22),
          DateTime(2026, 10, 21),
        ),
        isFalse,
      );
      expect(
        LicenseValidity.expiresBeforeReservation(null, DateTime(2026, 10, 21)),
        isFalse,
      );
    });
  });
}

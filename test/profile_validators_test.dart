import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/services/profile_validators.dart';

void main() {
  group('validadores del perfil (ProfileValidators)', () {
    test('acepta solo un DNI de ocho dígitos y un pasaporte alfanumérico', () {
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

    test('oculta todo salvo los dos primeros y los dos últimos caracteres', () {
      expect(ProfileValidators.maskDocument('12345678'), '12****78');
    });
  });

  group('vigencia de licencias (LicenseValidity)', () {
    final today = DateTime(2026, 10, 6);
    test('clasifica licencias faltantes, vigentes, por vencer y vencidas', () {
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

    test('avisa cuando la licencia vence antes del fin de la reserva', () {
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

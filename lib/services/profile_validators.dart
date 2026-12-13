class ProfileValidators {
  const ProfileValidators._();

  static bool isValidDocument(String type, String value) {
    final document = value.trim();
    if (document.isEmpty) return true;
    if (type == 'DNI') return RegExp(r'^\d{8}$').hasMatch(document);
    return RegExp(r'^[a-zA-Z0-9]{6,12}$').hasMatch(document);
  }

  static bool isValidEmail(String value) =>
      value.trim().isEmpty ||
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());

  static bool isValidPhone(String value) =>
      value.trim().isEmpty ||
      RegExp(r'^\+?[0-9 ()-]{7,20}$').hasMatch(value.trim());

  static String maskDocument(String value) {
    if (value.length <= 4) return '*' * value.length;
    return '${value.substring(0, 2)}${'*' * (value.length - 4)}${value.substring(value.length - 2)}';
  }
}

enum LicenseStatus { missing, valid, expiringSoon, expired }

class LicenseValidity {
  const LicenseValidity._();

  static LicenseStatus status(
    DateTime? expiry, {
    DateTime? today,
    int warningDays = 30,
  }) {
    if (expiry == null) return LicenseStatus.missing;
    final current = _date(today ?? DateTime.now());
    final expiration = _date(expiry);
    if (expiration.isBefore(current)) return LicenseStatus.expired;
    if (!expiration.isAfter(current.add(Duration(days: warningDays)))) {
      return LicenseStatus.expiringSoon;
    }
    return LicenseStatus.valid;
  }

  static bool expiresBeforeReservation(
    DateTime? expiry,
    DateTime reservationEnd,
  ) => expiry != null && _date(expiry).isBefore(_date(reservationEnd));

  static DateTime _date(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}

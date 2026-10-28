enum LicenseVehicle {
  car('Auto', 'car'),
  motorcycle('Moto', 'motorcycle'),
  mototaxi('Mototaxi', 'mototaxi');

  const LicenseVehicle(this.label, this.kind);
  final String label, kind;
  static LicenseVehicle? fromKind(String kind) {
    for (final value in values) {
      if (value.kind == kind) return value;
    }
    return null;
  }

  List<String> get categories => switch (this) {
    car => const ['A-I', 'A-IIa', 'A-IIb', 'A-IIIa', 'A-IIIb', 'A-IIIc'],
    motorcycle => const ['B-IIb', 'B-IIc'],
    mototaxi => const ['B-IIc'],
  };
}

class DriverLicense {
  const DriverLicense({
    this.id = '',
    required this.number,
    required this.category,
    required this.issuer,
    required this.issuedAt,
    required this.expiresAt,
    this.restrictions = '',
  });
  final String id, number, category, issuer, restrictions;
  final DateTime? issuedAt, expiresAt;
  static DateTime date(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);
  static String canonicalCategory(String value) {
    final normalized = value.trim().toUpperCase().replaceAll(' ', '');
    for (final category in [
      ...LicenseVehicle.car.categories,
      'B-IIa',
      'B-IIb',
      'B-IIc',
    ]) {
      if (category.toUpperCase() == normalized) return category;
    }
    return value.trim();
  }

  bool covers(LicenseVehicle vehicle) =>
      vehicle.categories.contains(canonicalCategory(category));
  String get maskedNumber {
    if (number.length <= 4) return '*' * number.length;
    return '${'*' * (number.length - 4)}${number.substring(number.length - 4)}';
  }

  String get duplicateKey =>
      '${category.trim().toUpperCase().startsWith('A-') ? 'A' : 'B'}|'
      '${number.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '')}|'
      '${issuer.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}';
  String? validationError({DateTime? today}) {
    if (number.trim().length < 4 ||
        number.trim().length > 40 ||
        RegExp(r'[\r\n\x00-\x1f]').hasMatch(number)) {
      return 'Escribe el número de licencia, entre 4 y 40 caracteres.';
    }
    if (!LicenseVehicle.values.any(covers)) {
      return 'Selecciona una categoría compatible.';
    }
    if (issuer.trim().length < 2 || issuer.trim().length > 160) {
      return 'Indica la entidad emisora.';
    }
    if (restrictions.length > 500) {
      return 'Las restricciones admiten hasta 500 caracteres.';
    }
    if (issuedAt == null || expiresAt == null) {
      return 'Completa las fechas de emisión y vencimiento.';
    }
    if (date(issuedAt!).isAfter(date(today ?? DateTime.now()))) {
      return 'La emisión no puede ser posterior a hoy.';
    }
    if (!date(expiresAt!).isAfter(date(issuedAt!))) {
      return 'El vencimiento debe ser posterior a la emisión.';
    }
    return null;
  }

  bool validFor(
    LicenseVehicle vehicle,
    DateTime start,
    DateTime end, {
    DateTime? today,
  }) =>
      validationError(today: today) == null &&
      covers(vehicle) &&
      !date(issuedAt!).isAfter(date(start)) &&
      !date(expiresAt!).isBefore(date(end));
  DriverLicense withId(String value) => DriverLicense(
    id: value,
    number: number.trim().toUpperCase(),
    category: canonicalCategory(category),
    issuer: issuer.trim(),
    issuedAt: issuedAt == null ? null : date(issuedAt!),
    expiresAt: expiresAt == null ? null : date(expiresAt!),
    restrictions: restrictions.trim(),
  );
  Map<String, Object?> toJson() => {
    'id': id,
    'licenseNumber': number,
    'licenseCategory': category,
    'licenseIssuer': issuer,
    'licenseIssuedAt': issuedAt?.toIso8601String(),
    'licenseExpiresAt': expiresAt?.toIso8601String(),
    'licenseRestrictions': restrictions,
    'verificationStatus': 'pendingReview',
  };
  factory DriverLicense.fromJson(String id, Map<String, dynamic> json) =>
      DriverLicense(
        id: id,
        number: json['licenseNumber'] as String? ?? '',
        category: canonicalCategory(json['licenseCategory'] as String? ?? ''),
        issuer: json['licenseIssuer'] as String? ?? '',
        issuedAt: DateTime.tryParse(json['licenseIssuedAt'] as String? ?? ''),
        expiresAt: DateTime.tryParse(json['licenseExpiresAt'] as String? ?? ''),
        restrictions: json['licenseRestrictions'] as String? ?? '',
      );
}

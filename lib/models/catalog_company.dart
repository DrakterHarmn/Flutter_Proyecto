import 'dart:math' as math;

import 'rental_company.dart';

/// A user-maintained pickup location, separate from external search caches.
class CatalogCompany {
  CatalogCompany({
    this.id = '',
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required Set<String> kinds,
    this.phone = '',
    this.companyId,
    this.branchName,
    this.sourceUrl,
    this.observedOn,
    this.coordinateNote,
    this.locationSource,
  }) : kinds = Set.unmodifiable(kinds);

  final String id, name, address, phone;
  final String? companyId,
      branchName,
      sourceUrl,
      observedOn,
      coordinateNote,
      locationSource;
  bool get isPublishedBranch => companyId != null && sourceUrl != null;
  String get displayName => branchName == null || branchName!.trim().isEmpty
      ? name
      : '$name · ${branchName!.split(' · recojo').first}';
  final double latitude, longitude;
  final Set<String> kinds;
  String get vehicleLabel => kinds.length == 2
      ? 'Autos y motos'
      : kinds.contains('car')
      ? 'Autos'
      : 'Motos';

  String? validationError() {
    if (name.trim().length < 3 || name.trim().length > 120) {
      return 'Escribe un nombre de empresa de 3 a 120 caracteres.';
    }
    if (address.trim().length < 6 || address.trim().length > 240) {
      return 'Escribe la dirección completa del local.';
    }
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      return 'Revisa las coordenadas del local.';
    }
    if (kinds.isEmpty || kinds.any((k) => k != 'car' && k != 'motorcycle')) {
      return 'Selecciona autos, motos o ambos.';
    }
    if (phone.trim().isNotEmpty &&
        !RegExp(r'^\+?[0-9 ()-]{6,24}$').hasMatch(phone.trim())) {
      return 'Revisa el teléfono de contacto.';
    }
    return null;
  }

  CatalogCompany withId(String value) => CatalogCompany(
    id: value,
    companyId: companyId,
    branchName: branchName,
    sourceUrl: sourceUrl,
    observedOn: observedOn,
    coordinateNote: coordinateNote,
    locationSource: locationSource,
    name: name.trim(),
    address: address.trim(),
    latitude: latitude,
    longitude: longitude,
    kinds: kinds,
    phone: phone.trim(),
  );

  String get duplicateKey =>
      '${name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}|'
      '${address.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}|'
      '${latitude.toStringAsFixed(5)}|${longitude.toStringAsFixed(5)}';

  double distanceFrom(double lat, double lng) {
    double rad(double x) => x * math.pi / 180;
    final a =
        math.pow(math.sin(rad(latitude - lat) / 2), 2) +
        math.cos(rad(lat)) *
            math.cos(rad(latitude)) *
            math.pow(math.sin(rad(longitude - lng) / 2), 2);
    return 6371000 * 2 * math.asin(math.sqrt(a.clamp(0, 1)));
  }

  RentalCompany asPickup(
    String kind, {
    double? fromLatitude,
    double? fromLongitude,
  }) => RentalCompany(
    id: id,
    name: name,
    address: address,
    latitude: latitude,
    longitude: longitude,
    distanceMeters: fromLatitude == null || fromLongitude == null
        ? 0
        : distanceFrom(fromLatitude, fromLongitude),
    primaryType: isPublishedBranch
        ? 'published_${kind}_rental'
        : 'catalog_${kind}_rental',
  );

  Map<String, Object?> toJson() => {
    'companyId': companyId,
    'branchName': branchName,
    'sourceUrl': sourceUrl,
    'observedOn': observedOn,
    'coordinateNote': coordinateNote,
    'locationSource': locationSource,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'kinds': kinds.toList()..sort(),
    'phone': phone,
  };
  factory CatalogCompany.fromJson(String id, Map<String, dynamic> json) =>
      CatalogCompany(
        id: id,
        companyId: json['companyId'] as String?,
        branchName: json['branchName'] as String?,
        sourceUrl: json['sourceUrl'] as String?,
        observedOn: json['observedOn'] as String?,
        coordinateNote: json['coordinateNote'] as String?,
        locationSource: json['locationSource'] as String?,
        name: json['name'] as String,
        address: json['address'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        kinds: (json['kinds'] as List).cast<String>().toSet(),
        phone: json['phone'] as String? ?? '',
      );
}

import 'package:flutter/foundation.dart';

@immutable
class RentalCompany {
  const RentalCompany({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    required this.primaryType,
  });
  final String id, name, address, primaryType;
  final double latitude, longitude, distanceMeters;

  factory RentalCompany.fromJson(Map<String, dynamic> json) => RentalCompany(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String? ?? '',
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    distanceMeters: (json['distanceMeters'] as num?)?.toDouble() ?? 0,
    primaryType: json['primaryType'] as String? ?? '',
  );
}

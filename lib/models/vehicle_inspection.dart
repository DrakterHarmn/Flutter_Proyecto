import 'package:flutter/foundation.dart';

/// Momento del alquiler en el que se registra la evidencia.
enum InspectionKind {
  pickup('Entrega'),
  dropoff('Devolución');

  const InspectionKind(this.label);
  final String label;

  static InspectionKind fromName(String value) =>
      values.firstWhere((kind) => kind.name == value);
}

/// Acta de entrega o devolución: quién (huella/PIN), qué (foto),
/// dónde (coordenadas) y cuándo (fecha y hora del dispositivo).
@immutable
class VehicleInspection {
  const VehicleInspection({
    required this.id,
    required this.reservationId,
    required this.kind,
    required this.photoName,
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.takenAt,
    required this.verifiedByDevice,
  });

  final String id, reservationId, photoName;
  final InspectionKind kind;
  final double latitude, longitude, accuracyMeters;
  final DateTime takenAt;
  final bool verifiedByDevice;

  Map<String, Object> toJson() => {
    'id': id,
    'reservationId': reservationId,
    'kind': kind.name,
    'photoName': photoName,
    'latitude': latitude,
    'longitude': longitude,
    'accuracyMeters': accuracyMeters,
    'takenAt': takenAt.toUtc().toIso8601String(),
    'verifiedByDevice': verifiedByDevice,
  };

  factory VehicleInspection.fromJson(Map<String, dynamic> json) =>
      VehicleInspection(
        id: json['id'] as String,
        reservationId: json['reservationId'] as String,
        kind: InspectionKind.fromName(json['kind'] as String),
        photoName: json['photoName'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        accuracyMeters: (json['accuracyMeters'] as num).toDouble(),
        takenAt: DateTime.parse(json['takenAt'] as String),
        verifiedByDevice: json['verifiedByDevice'] as bool? ?? false,
      );
}

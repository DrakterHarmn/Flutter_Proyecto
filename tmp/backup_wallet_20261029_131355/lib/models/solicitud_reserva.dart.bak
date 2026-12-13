import 'package:flutter/foundation.dart';

import 'payment_method.dart';
import 'driver_license.dart';
import 'reservation_approval.dart';

@immutable
class SolicitudReserva {
  const SolicitudReserva({
    required this.id,
    required this.vehiculoId,
    required this.vehiculoNombre,
    required this.tipo,
    required this.inicio,
    required this.fin,
    required this.dias,
    required this.tarifaDiaria,
    this.seguro = 0,
    this.tasaServicio = 0,
    required this.total,
    required this.lugarId,
    required this.empresaNombre,
    required this.empresaDireccion,
    required this.estado,
    required this.facturaId,
    required this.pais,
    required this.cliente,
    this.paymentMethod,
    this.driverLicense,
    this.approval,
  });
  final String id, vehiculoId, vehiculoNombre, tipo, lugarId, estado;
  final String facturaId, pais, cliente;
  final String? empresaNombre, empresaDireccion;
  final DateTime inicio, fin;
  final int dias;
  final double tarifaDiaria, seguro, tasaServicio, total;
  final PaymentMethod? paymentMethod;
  final DriverLicense? driverLicense;
  final ReservationApproval? approval;

  factory SolicitudReserva.fromJson(
    Map<String, dynamic> json,
  ) => SolicitudReserva(
    approval: json['approval'] is Map<String, dynamic>
        ? ReservationApproval.fromJson(json['approval'] as Map<String, dynamic>)
        : null,
    id: json['id'] as String,
    vehiculoId: json['vehicleId'] as String,
    vehiculoNombre: json['vehicleName'] as String,
    tipo: json['kind'] as String,
    inicio: DateTime.parse(json['start'] as String),
    fin: DateTime.parse(json['end'] as String),
    dias: json['days'] as int,
    tarifaDiaria: (json['dailyRate'] as num).toDouble(),
    seguro: (json['insurance'] as num?)?.toDouble() ?? 0,
    tasaServicio: (json['serviceFee'] as num?)?.toDouble() ?? 0,
    total: (json['estimate'] as num).toDouble(),
    lugarId: json['companyId'] as String? ?? json['placeId'] as String? ?? '',
    empresaNombre: json['companyName'] as String?,
    empresaDireccion: json['companyAddress'] as String?,
    estado: json['status'] as String,
    facturaId: json['invoiceId'] as String? ?? 'FAC-${json['id']}',
    pais: json['country'] as String? ?? 'Perú',
    cliente: json['customerName'] as String? ?? 'Cliente de prueba',
    paymentMethod: PaymentMethod.fromId(json['paymentMethod'] as String?),
    driverLicense: json['driverLicense'] is Map<String, dynamic>
        ? DriverLicense.fromJson(
            (json['driverLicense'] as Map<String, dynamic>)['id'] as String? ??
                '',
            json['driverLicense'] as Map<String, dynamic>,
          )
        : null,
  );
}

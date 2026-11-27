import 'package:flutter/foundation.dart';

@immutable
class Vehiculo {
  const Vehiculo({
    required this.id,
    required this.nombre,
    required this.marca,
    required this.categoria,
    required this.tipo,
    required this.precioDiario,
    required this.imagen,
    required this.transmision,
    required this.asientos,
    this.cilindradaCc,
    required this.combustible,
    this.currency = 'PEN',
    this.branchId,
    this.companyId,
    this.companyName,
    this.branchName,
    this.sourceUrl,
    this.observedOn,
    this.capacityConfirmed = true,
    this.rateTiers = const [],
  });
  final String id,
      nombre,
      marca,
      categoria,
      tipo,
      imagen,
      transmision,
      combustible;
  final String currency;
  final String? branchId,
      companyId,
      companyName,
      branchName,
      sourceUrl,
      observedOn;
  final bool capacityConfirmed;
  final List<DailyRateTier> rateTiers;
  String get currencySymbol => currency == 'USD' ? 'US\$' : 'S/';
  bool get isPublishedListing => sourceUrl != null;
  double rateForDays(int days) {
    var rate = precioDiario;
    for (final tier in rateTiers) {
      if (days >= tier.minDays) rate = tier.dailyRate;
    }
    return rate;
  }

  String priceLabel(int days) =>
      '$currencySymbol ${rateForDays(days).toStringAsFixed(2)}';
  Map<String, Object?> get referenceData => {
    'currency': currency,
    'companyId': companyId,
    'companyName': companyName,
    'branchName': branchName,
    'sourceUrl': sourceUrl,
    'observedOn': observedOn,
    'capacityConfirmed': capacityConfirmed,
    'tiers': rateTiers.map((t) => [t.minDays, t.dailyRate]).toList(),
  };
  final double precioDiario;
  final int asientos;
  final int? cilindradaCc;

  factory Vehiculo.fromJson(Map<String, dynamic> json) => Vehiculo(
    currency: json['currency'] as String? ?? 'PEN',
    branchId: json['branchId'] as String?,
    companyId: json['companyId'] as String?,
    companyName: json['companyName'] as String?,
    branchName: json['branchName'] as String?,
    sourceUrl: json['sourceUrl'] as String?,
    observedOn: json['observedOn'] as String?,
    capacityConfirmed: json['capacityConfirmed'] as bool? ?? true,
    rateTiers: (json['tiers'] as List? ?? [])
        .map(
          (t) => DailyRateTier((t[0] as num).toInt(), (t[1] as num).toDouble()),
        )
        .toList(),
    id: json['id'] as String,
    nombre: json['name'] as String,
    marca: json['brand'] as String,
    categoria: json['category'] as String,
    tipo: json['kind'] as String,
    precioDiario: (json['dailyRate'] as num).toDouble(),
    imagen: json['image'] as String? ?? '',
    transmision: json['transmission'] as String,
    asientos: json['seats'] as int,
    cilindradaCc: json['engineCc'] as int?,
    combustible: json['fuel'] as String,
  );
}

class DailyRateTier {
  const DailyRateTier(this.minDays, this.dailyRate);
  final int minDays;
  final double dailyRate;
}

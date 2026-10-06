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
  });
  final String id,
      nombre,
      marca,
      categoria,
      tipo,
      imagen,
      transmision,
      combustible;
  final double precioDiario;
  final int asientos;
  final int? cilindradaCc;

  factory Vehiculo.fromJson(Map<String, dynamic> json) => Vehiculo(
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

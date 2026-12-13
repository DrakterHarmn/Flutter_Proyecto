import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/vehiculo.dart';
import 'app_firebase.dart';

/// Vehículo publicado por una empresa en la colección `company_vehicles`.
///
/// La app de clientes solo LEE esta colección. La escribirá un sistema
/// aparte para empresas (o una importación con Admin SDK); el formato está
/// documentado en docs/COMPANY_FLEET_FEED.md.
class CompanyVehicle {
  const CompanyVehicle({
    this.id = '',
    required this.companyId,
    required this.branchId,
    required this.name,
    required this.brand,
    required this.category,
    required this.kind,
    required this.dailyRate,
    required this.currency,
    required this.seats,
    required this.transmission,
    required this.fuel,
    required this.image,
    this.engineCc,
    this.available = true,
  });

  /// Prefijo de los ids locales, para no chocar con la flota verificada.
  static const localPrefix = 'cv:';

  final String id, companyId, branchId, name, brand, category, kind;
  final double dailyRate;
  final String currency, transmission, fuel, image;
  final int seats;
  final int? engineCc;
  final bool available;

  factory CompanyVehicle.fromFirestore(String id, Map<String, dynamic> d) =>
      CompanyVehicle(
        id: id,
        companyId: d['companyId'] as String,
        branchId: d['branchId'] as String,
        name: d['name'] as String,
        brand: d['brand'] as String,
        category: d['category'] as String,
        kind: d['kind'] as String,
        dailyRate: (d['dailyRate'] as num).toDouble(),
        currency: d['currency'] as String,
        seats: (d['seats'] as num).toInt(),
        transmission: d['transmission'] as String,
        fuel: d['fuel'] as String,
        engineCc: (d['engineCc'] as num?)?.toInt(),
        image: d['image'] as String,
        available: d['available'] as bool? ?? false,
      );

  /// Versión para el catálogo del cliente.
  Vehiculo toVehiculo({String? companyName, String? branchName}) => Vehiculo(
    id: '$localPrefix$id',
    nombre: name,
    marca: brand,
    categoria: category,
    tipo: kind,
    precioDiario: dailyRate,
    imagen: image,
    transmision: transmission,
    asientos: seats,
    cilindradaCc: engineCc,
    combustible: fuel,
    currency: currency,
    branchId: branchId,
    companyId: companyId,
    companyName: companyName,
    branchName: branchName,
  );
}

/// Fuente de la flota publicada por las empresas (solo lectura).
abstract interface class CompanyFleetStore {
  /// Vehículos disponibles de todas las empresas.
  Future<List<CompanyVehicle>> publishedVehicles();
}

class FirestoreCompanyFleetStore implements CompanyFleetStore {
  FirestoreCompanyFleetStore({FirebaseFirestore? firestore})
    : _db = firestore ?? AppFirebase.firestore;
  final FirebaseFirestore _db;

  @override
  Future<List<CompanyVehicle>> publishedVehicles() async {
    final snap = await _db
        .collection('company_vehicles')
        .where('available', isEqualTo: true)
        .limit(300)
        .get()
        .timeout(const Duration(seconds: 20));
    final vehicles = <CompanyVehicle>[];
    for (final d in snap.docs) {
      try {
        vehicles.add(CompanyVehicle.fromFirestore(d.id, d.data()));
      } catch (_) {
        // Un documento mal formado no debe ocultar el resto de la flota.
      }
    }
    return vehicles;
  }
}

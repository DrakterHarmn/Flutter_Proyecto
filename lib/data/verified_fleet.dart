import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/vehiculo.dart';
import '../models/catalog_company.dart';

/// Versioned public listings. These are models, never a claim of live stock.
class VerifiedFleet {
  VerifiedFleet._(this.companies, this.branches, this.vehicles);
  final List<Map<String, dynamic>> companies;
  final List<CatalogCompany> branches;
  final List<Vehiculo> vehicles;
  static Future<VerifiedFleet> load() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/data/verified_fleet.json'),
    ) as Map<String, dynamic>;
    final providers = (json['companies'] as List).cast<Map<String, dynamic>>();
    final branches = (json['branches'] as List)
        .cast<Map<String, dynamic>>()
        .map((b) {
          final company = providers.singleWhere(
            (c) => c['id'] == b['companyId'],
          );
          return CatalogCompany(
            id: b['id'] as String,
            name: company['name'] as String,
            address: b['address'] as String,
            latitude: (b['latitude'] as num).toDouble(),
            longitude: (b['longitude'] as num).toDouble(),
            kinds: (b['kinds'] as List).cast<String>().toSet(),
            phone: company['phone'] as String,
            companyId: company['id'] as String,
            branchName: b['name'] as String,
            sourceUrl: b['sourceUrl'] as String,
            coordinateNote: b['coordinateNote'] as String,
            locationSource: b['locationSource'] as String,
            observedOn: json['observedOn'] as String,
          );
        })
        .toList();
    final vehicles = (json['vehicles'] as List).cast<Map<String, dynamic>>().map((
      v,
    ) {
      final car = v['kind'] == 'car';
      final branch = branches.singleWhere((b) => b.kinds.contains(v['kind']));
      return Vehiculo.fromJson({
        ...v,
        'image': v['image'] as String? ?? '',
        'branchId': branch.id,
        'companyId': branch.companyId,
        'companyName': branch.name,
        'branchName': branch.branchName,
        'observedOn': json['observedOn'],
        'sourceUrl': car
            ? 'https://rentalcarperu.com/catalogo?categoria=all'
            : 'https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/${v['slug']}/',
      });
    }).toList();
    if (vehicles.length != 20 ||
        vehicles.map((v) => v.id).toSet().length != 20) {
      throw StateError(
        'El catálogo público debe contener 20 modelos distintos.',
      );
    }
    return VerifiedFleet._(providers, branches, vehicles);
  }
}

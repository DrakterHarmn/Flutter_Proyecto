import 'dart:convert';

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'drift_repository_test.dart' show TestCipher;

void main() {
  for (final kind in ['car', 'motorcycle']) {
    test(
      '$kind query includes sales and distinguishes rental availability',
      () async {
        String? query;
        final service = OsmCompanySearch(
          client: MockClient((request) async {
            query = Uri.splitQueryString(request.body)['data'];
            return http.Response(
              jsonEncode({
                'elements': [
                  {
                    'type': 'node',
                    'id': 1,
                    'lat': -12.121,
                    'lon': -77.03,
                    'tags': {'name': 'Venta cercana', 'shop': kind},
                  },
                  {
                    'type': 'node',
                    'id': 2,
                    'lat': -12.122,
                    'lon': -77.03,
                    'tags': {
                      'name': 'Venta con alquiler',
                      'shop': kind,
                      '$kind:rental': 'yes',
                    },
                  },
                  {
                    'type': 'way',
                    'id': 3,
                    'center': {'lat': -12.123, 'lon': -77.03},
                    'tags': {
                      'name': 'Solo alquiler',
                      'amenity': '${kind}_rental',
                    },
                  },
                  {
                    'type': 'node',
                    'id': 4,
                    'lat': -12.124,
                    'lon': -77.03,
                    'tags': {
                      'name': 'Venta sin alquiler',
                      'shop': kind,
                      '$kind:rental': 'no',
                    },
                  },
                  {
                    'type': 'node',
                    'id': 5,
                    'lat': -13.0,
                    'lon': -77.03,
                    'tags': {'name': 'Fuera del radio', 'shop': kind},
                  },
                ],
              }),
              200,
            );
          }),
        );
        try {
          final companies = await service.search(
            latitude: -12.121,
            longitude: -77.03,
            kind: kind,
            radiusMeters: 3000,
          );
          expect(query, contains('["shop"="$kind"]'));
          expect(query, contains('["amenity"="${kind}_rental"]'));
          expect(companies, hasLength(4));
          expect(companies.first.isSalesOnly, true);
          expect(
            companies.first.categoryLabel,
            contains('alquiler por confirmar'),
          );
          expect(companies[1].primaryType, '${kind}_sales_and_rental');
          expect(companies[1].isSalesOnly, false);
          expect(companies[2].primaryType, '${kind}_rental');
          expect(companies[3].isSalesOnly, true);
        } finally {
          service.close();
        }
      },
    );
  }

  test(
    'fresh legacy rental-only cache does not hide sales in a new search',
    () async {
      var requests = 0;
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
        companySearch: OsmCompanySearch(
          client: MockClient((_) async {
            requests++;
            return http.Response(
              '{"elements":[{"type":"node","id":99,"lat":-12.121,"lon":-77.03,"tags":{"name":"Concesionario","shop":"car"}}]}',
              200,
            );
          }),
        ),
      );
      try {
        await repo.initialize(AppController.catalogoDemo);
        await repo.database.customStatement(
          'INSERT INTO company_searches (query_key,kind,latitude,longitude,radius_meters,fetched_at) VALUES (?, ?, ?, ?, ?, ?)',
          [
            'car:-12.1210:-77.0300:15000',
            'car',
            -12.121,
            -77.03,
            15000,
            DateTime.now().millisecondsSinceEpoch ~/ 1000,
          ],
        );
        final result = await repo.searchCompanies(
          latitude: -12.121,
          longitude: -77.03,
          kind: 'car',
          radiusMeters: 3000,
        );
        expect(requests, 1);
        expect(result.fromCache, false);
        expect(result.companies.single.primaryType, 'car_sales');
        final cached = await repo.searchCompanies(
          latitude: -12.121,
          longitude: -77.03,
          kind: 'car',
          radiusMeters: 3000,
        );
        expect(requests, 1);
        expect(cached.companies.single.isSalesOnly, true);
      } finally {
        await repo.close();
      }
    },
  );
}

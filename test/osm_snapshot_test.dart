import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';

void main() {
  final snapshot = File('assets/data/osm_snapshot.json').readAsStringSync();

  test('Lima usa la copia incluida de OpenStreetMap sin conexión', () async {
    var requests = 0;
    final search = OsmCompanySearch(
      client: MockClient((_) async {
        requests++;
        return http.Response('at capacity', 502);
      }),
      snapshotLoader: () async => snapshot,
    );
    addTearDown(search.close);
    final companies = await search.search(
      latitude: -12.0975,
      longitude: -77.03,
      kind: 'car',
      radiusMeters: 15000,
    );
    expect(requests, 0);
    expect(companies, isNotEmpty);
    expect(companies.any((c) => c.primaryType == 'car_rental'), isTrue);
    expect(
      companies.every((c) => c.distanceMeters <= 15000),
      isTrue,
      reason: 'the radius still applies to the copy',
    );
  });

  test('las motos de Cusco también salen de la copia', () async {
    final search = OsmCompanySearch(
      client: MockClient((_) async => http.Response('down', 502)),
      snapshotLoader: () async => snapshot,
    );
    addTearDown(search.close);
    final companies = await search.search(
      latitude: -13.5163,
      longitude: -71.9786,
      kind: 'motorcycle',
      radiusMeters: 8000,
    );
    expect(companies, isNotEmpty);
  });

  test('fuera de las zonas copiadas sigue buscando en línea', () async {
    final hosts = <String>[];
    final search = OsmCompanySearch(
      client: MockClient((request) async {
        hosts.add(request.url.host);
        return http.Response('{"elements":[]}', 200);
      }),
      snapshotLoader: () async => snapshot,
    );
    addTearDown(search.close);
    await search.search(
      latitude: -16.4,
      longitude: -71.53,
      kind: 'car',
      radiusMeters: 3000,
    );
    expect(hosts, ['overpass-api.de']);
  });
}

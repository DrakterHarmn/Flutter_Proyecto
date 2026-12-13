import 'dart:async';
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

class HangingClient extends http.BaseClient {
  final requests = <http.AbortableRequest>[];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    requests.add(request as http.AbortableRequest);
    return Completer<http.StreamedResponse>().future;
  }
}

http.Response places({bool empty = false}) => http.Response(
  jsonEncode({
    'elements': empty
        ? []
        : [
            {
              'type': 'node',
              'id': 1,
              'lat': -12.0,
              'lon': -77.0,
              'tags': {'name': 'Empresa cercana', 'amenity': 'car_rental'},
            },
            {
              'type': 'node',
              'id': 2,
              'lat': -12.04,
              'lon': -77.0,
              'tags': {'name': 'Empresa distante', 'amenity': 'car_rental'},
            },
          ],
  }),
  200,
);
void main() {
  test('las conexiones colgadas expiran y cancelan cada solicitud', () async {
    final client = HangingClient();
    final search = OsmCompanySearch(
      client: client,
      requestTimeout: const Duration(milliseconds: 20),
    );
    addTearDown(search.close);
    await expectLater(
      search
          .search(
            latitude: -12,
            longitude: -77,
            kind: 'car',
            radiusMeters: 3000,
          )
          .timeout(const Duration(seconds: 2)),
      throwsA(isA<OsmSearchException>()),
    );
    expect(client.requests, hasLength(OsmCompanySearch.endpoints.length));
    await Future.wait(client.requests.map((r) => r.abortTrigger!))
        .timeout(const Duration(seconds: 1));
  });
  test('las respuestas que se quedan a medias también tienen tiempo límite y pueden usar la alternativa', () async {
    final stream = StreamController<List<int>>();
    var calls = 0;
    final client = MockClient.streaming((request, _) async {
      calls++;
      return calls == 1
          ? http.StreamedResponse(stream.stream, 200)
          : http.StreamedResponse(
              Stream.value(utf8.encode('{"elements":[]}')),
              200,
            );
    });
    final search = OsmCompanySearch(
      client: client,
      requestTimeout: const Duration(milliseconds: 20),
    );
    addTearDown(search.close);
    expect(
      await search.search(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 3000,
      ),
      isEmpty,
    );
    expect(calls, 2);
    unawaited(stream.close());
  });
  group('caché de empresas', () {
    late DriftRentalRepository repo;
    var calls = 0;
    var offline = false;
    var empty = false;
    setUp(() async {
      calls = 0;
      offline = false;
      empty = false;
      repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
        companySearch: OsmCompanySearch(
          client: MockClient((_) async {
            calls++;
            if (offline) throw http.ClientException('offline');
            return places(empty: empty);
          }),
        ),
      );
      await repo.initialize(AppController.catalogoDemo);
    });
    tearDown(() => repo.close());
    Future<void> age(int minutes) async => repo.database.customStatement(
      'UPDATE company_searches SET fetched_at = ?',
      [
        DateTime.now()
                .toUtc()
                .subtract(Duration(minutes: minutes))
                .millisecondsSinceEpoch ~/
            1000,
      ],
    );
    test('los resultados recientes evitan repetir una consulta lenta aun después de diez minutos', () async {
      await repo.searchCompanies(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 8000,
      );
      await age(10);
      offline = true;
      final result = await repo.searchCompanies(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 8000,
      );
      expect(calls, 1);
      expect(result.companies, hasLength(2));
      expect(result.fromCache, true);
    });
    test('un área grande en caché sirve para una búsqueda más pequeña filtrando bien la distancia', () async {
      await repo.searchCompanies(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 8000,
      );
      final result = await repo.searchCompanies(
        latitude: -12.001,
        longitude: -77,
        kind: 'car',
        radiusMeters: 3000,
      );
      expect(calls, 1);
      expect(result.companies.single.id, 'node/1');
      expect(result.companies.single.distanceMeters, lessThan(3000));
    });
    test('las búsquedas vacías caducan antes para poder encontrar lugares recién agregados', () async {
      empty = true;
      await repo.searchCompanies(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 3000,
      );
      await age(3);
      empty = false;
      final result = await repo.searchCompanies(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 3000,
      );
      expect(calls, 2);
      expect(result.companies.single.id, 'node/1');
    });
    test('sin conexión, la alternativa no puede devolver lugares fuera del radio pedido', () async {
      await repo.searchCompanies(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 8000,
      );
      await age(30);
      offline = true;
      final result = await repo.searchCompanies(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 3000,
      );
      expect(result.companies.single.id, 'node/1');
      expect(result.notice, contains('guardados'));
    });
    test(
      'las búsquedas simultáneas no borran ni reemplazan la ubicación activa',
      () async {
        final controller = AppController(repository: repo);
        await controller.inicializar();
        final first = controller.searchCompanies(
          lat: -12,
          lng: -77,
          kind: 'car',
          radius: 3000,
        );
        await controller.searchCompanies(
          lat: -13,
          lng: -76,
          kind: 'motorcycle',
          radius: 8000,
        );
        await first;
        expect(controller.latitude, -12);
        expect(controller.tipoBusqueda, 'car');
        expect(controller.buscandoEmpresas, false);
        expect(calls, 1);
        controller.dispose();
      },
    );
  });
}

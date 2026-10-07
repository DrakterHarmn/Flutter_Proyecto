import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';
import 'package:alquiler_vehiculos/theme/app_theme.dart';

void main() {
  test('temporary server failure uses the alternative instance', () async {
    final hosts = <String>[];
    final service = OsmCompanySearch(
      client: MockClient((request) async {
        hosts.add(request.url.host);
        return hosts.length == 1
            ? http.Response('Unavailable', 503)
            : http.Response('{"elements":[]}', 200);
      }),
    );
    addTearDown(service.close);
    expect(
      await service.search(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 3000,
      ),
      isEmpty,
    );
    expect(hosts, ['overpass-api.de', 'overpass.private.coffee']);
  });

  test('rate limiting does not trigger another server request', () async {
    var requests = 0;
    final service = OsmCompanySearch(
      client: MockClient((_) async {
        requests++;
        return http.Response('Busy', 429);
      }),
    );
    addTearDown(service.close);
    await expectLater(
      service.search(
        latitude: -12,
        longitude: -77,
        kind: 'car',
        radiusMeters: 3000,
      ),
      throwsA(isA<OsmSearchException>()),
    );
    expect(requests, 1);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'vehicle chips have readable text in ${dark ? "dark" : "light"} mode',
      (tester) async {
        final theme = dark ? AppTheme.dark() : AppTheme.light();
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: Chip(
                avatar: Icon(Icons.people_outline),
                label: Text('5 plazas'),
              ),
            ),
          ),
        );
        final context = tester.element(find.text('5 plazas'));
        final foreground = DefaultTextStyle.of(context).style.color!;
        final background = theme.chipTheme.backgroundColor!;
        final a = foreground.computeLuminance();
        final b = background.computeLuminance();
        final contrast =
            (a > b ? a + .05 : b + .05) / (a > b ? b + .05 : a + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
        expect(tester.takeException(), isNull);
      },
    );
  }
}

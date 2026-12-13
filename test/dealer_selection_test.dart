import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/main.dart';
import 'package:alquiler_vehiculos/models/rental_company.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/services/osm_company_search.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'drift_repository_test.dart' show TestCipher;

void main() {
  testWidgets(
    'un concesionario solo de ventas aparece y exige que el cliente confirme el alquiler antes de elegir el recojo',
    (tester) async {
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        cipher: TestCipher(),
        legacyLoader: () async => null,
        companySearch: OsmCompanySearch(
          client: MockClient(
            (_) async => http.Response(
              '{"elements":[{"type":"node","id":99,"lat":-12.121,"lon":-77.03,"tags":{"name":"Concesionario de prueba","shop":"car"}}]}',
              200,
            ),
          ),
        ),
      );
      final app = AppController(repository: repo);
      await app.inicializar();
      RentalCompany? selected;
      try {
        await tester.pumpWidget(
          AppScope(
            controller: app,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    child: const Text('Elegir local'),
                    onPressed: () async {
                      selected = await Navigator.push<RentalCompany>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CompanyPickerScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Elegir local'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Explorar OSM'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Venta de vehículos'), findsOneWidget);
        await tester.tap(find.text('Concesionario de prueba').last);
        await tester.pumpAndSettle();
        expect(find.text('Confirma el servicio de alquiler'), findsOneWidget);
        expect(selected, isNull);
        await tester.tap(find.text('Volver'));
        await tester.pumpAndSettle();
        expect(selected, isNull);
        await tester.tap(find.text('Concesionario de prueba').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirmé el alquiler con la empresa'));
        await tester.pumpAndSettle();
        expect(selected!.primaryType, 'car_sales');
        expect(selected!.name, 'Concesionario de prueba');
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        app.dispose();
        await repo.close();
      }
    },
  );
}

import 'package:alquiler_vehiculos/database/database.dart';
import 'package:alquiler_vehiculos/repositories/drift_rental_repository.dart';
import 'package:alquiler_vehiculos/services/company_fleet_store.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drift_repository_test.dart' show TestCipher;

const _branch = 'branch:rental-car-la-victoria';

CompanyVehicle _accent({bool available = true, String id = 'doc1'}) =>
    CompanyVehicle(
      id: id,
      companyId: 'provider:rental-car-peru',
      branchId: _branch,
      name: 'Hyundai Accent',
      brand: 'Hyundai',
      category: 'Sedán',
      kind: 'car',
      dailyRate: 95,
      currency: 'PEN',
      seats: 5,
      transmission: 'Automática',
      fuel: 'Gasolina',
      image: 'assets/autos/hyundai.jpg',
      available: available,
    );

class _FakeStore implements CompanyFleetStore {
  List<CompanyVehicle> published = [_accent()];
  @override
  Future<List<CompanyVehicle>> publishedVehicles() async =>
      published.where((v) => v.available).toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'published company vehicles join the catalog and hidden ones are archived',
    () async {
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        seedVerifiedFleet: true,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      final store = _FakeStore();
      final app = AppController(repository: repo, fleetStore: store);
      addTearDown(() async {
        app.dispose();
        await repo.close();
      });
      await app.inicializar();
      await app.refreshCompanyFleet();
      final accent = app.vehiculos.singleWhere((v) => v.id == 'cv:doc1');
      expect(accent.companyName, 'Rental Car Perú');
      expect(accent.branchId, _branch);
      expect(accent.precioDiario, 95);
      // Se puede reservar y guardar como favorito: existe en la base local.
      await app.alternarFavorito('cv:doc1');
      expect(app.favoritos, contains('cv:doc1'));

      store.published = [_accent(available: false)];
      await app.refreshCompanyFleet();
      expect(app.vehiculos.where((v) => v.id == 'cv:doc1'), isEmpty);
      // Los modelos del catálogo publicado siguen ahí.
      expect(app.vehiculos.where((v) => v.tipo == 'car'), hasLength(12));
    },
  );

  test(
    'unknown branches are ignored instead of breaking the catalog',
    () async {
      final repo = DriftRentalRepository(
        database: AppDatabase(NativeDatabase.memory()),
        seedVerifiedFleet: true,
        cipher: TestCipher(),
        legacyLoader: () async => null,
      );
      addTearDown(repo.close);
      await repo.initialize(const []);
      await repo.replaceCompanyVehicles([
        CompanyVehicle(
          id: 'x',
          companyId: 'c',
          branchId: 'branch:no-existe',
          name: 'Fantasma',
          brand: 'B',
          category: 'C',
          kind: 'car',
          dailyRate: 10,
          currency: 'PEN',
          seats: 4,
          transmission: 'Manual',
          fuel: 'Gasolina',
          image: 'assets/autos/ford.jpg',
        ).toVehiculo(),
      ]);
      expect((await repo.vehicles()).where((v) => v.id == 'cv:x'), isEmpty);
    },
  );
}

import 'package:drift/drift.dart';

import 'fleet_companies.dart';

@DataClassName('DbVehicle')
class Vehicles extends Table {
  TextColumn get branchId => text().nullable().references(
    FleetBranches,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get referenceData => text().nullable()();
  TextColumn get id => text().withLength(min: 1, max: 128)();
  TextColumn get name => text()();
  TextColumn get brand => text()();
  TextColumn get category => text()();
  TextColumn get kind => text()();
  IntColumn get dailyRateCents => integer()();
  TextColumn get image => text()();
  TextColumn get transmission => text()();
  IntColumn get seats => integer()();
  IntColumn get engineCc => integer().nullable()();
  TextColumn get fuel => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) > 0)',
    "CHECK (kind IN ('car', 'motorcycle'))",
    'CHECK (daily_rate_cents >= 0)',
    'CHECK (seats > 0)',
    'CHECK (engine_cc IS NULL OR engine_cc > 0)',
  ];
}

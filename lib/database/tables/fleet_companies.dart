import 'package:drift/drift.dart';

@DataClassName('DbFleetCompany')
class FleetCompanies extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text()();
  TextColumn get sourceUrl => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DbFleetBranch')
class FleetBranches extends Table {
  TextColumn get id => text()();
  TextColumn get companyId =>
      text().references(FleetCompanies, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text()();
  TextColumn get address => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get sourceUrl => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

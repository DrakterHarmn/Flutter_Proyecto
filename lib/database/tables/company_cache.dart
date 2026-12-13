import 'package:drift/drift.dart';

@DataClassName('DbCompanySearch')
class CompanySearches extends Table {
  TextColumn get queryKey => text()();
  TextColumn get kind => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  IntColumn get radiusMeters => integer()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {queryKey};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('car', 'motorcycle'))",
    'CHECK (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180)',
    'CHECK (radius_meters > 0)',
  ];
}

@DataClassName('DbCachedCompany')
class CachedCompanies extends Table {
  TextColumn get queryKey => text().references(
    CompanySearches,
    #queryKey,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get address => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get primaryType => text()();

  @override
  Set<Column<Object>> get primaryKey => {queryKey, id};

  @override
  List<String> get customConstraints => [
    'CHECK (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180)',
  ];
}

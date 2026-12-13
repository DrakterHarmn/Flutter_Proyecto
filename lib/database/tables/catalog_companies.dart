import 'package:drift/drift.dart';

import 'profiles.dart';

@DataClassName('DbCatalogCompany')
class CatalogCompanies extends Table {
  TextColumn get ownerId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get id => text()();
  TextColumn get privateData => text()();
  @override
  Set<Column<Object>> get primaryKey => {ownerId, id};
  @override
  List<String> get customConstraints => [
    'CHECK (length(id) > 0)',
    "CHECK (private_data LIKE 'enc:v1:%')",
  ];
}

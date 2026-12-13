import 'package:drift/drift.dart';

import 'profiles.dart';

/// Multiple documents per identity. Personal data stays in encrypted JSON.
/// Newly registered licenses contain no photographs.
@DataClassName('DbDriverLicense')
class DriverLicenses extends Table {
  TextColumn get id => text().withLength(min: 1, max: 320)();
  TextColumn get ownerId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get privateData => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) > 0)',
    "CHECK (private_data LIKE 'enc:v1:%')",
  ];
}

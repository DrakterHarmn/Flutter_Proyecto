import 'package:drift/drift.dart';

import 'profiles.dart';

@DataClassName('DbSupportRecord')
class SupportRecords extends Table {
  TextColumn get ownerId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get id => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {ownerId, id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) > 0)',
    "CHECK (payload LIKE 'enc:v1:%')",
  ];
}

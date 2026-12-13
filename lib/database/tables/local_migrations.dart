import 'package:drift/drift.dart';

@DataClassName('DbLocalMigration')
class LocalMigrations extends Table {
  TextColumn get id => text()();
  DateTimeColumn get appliedAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

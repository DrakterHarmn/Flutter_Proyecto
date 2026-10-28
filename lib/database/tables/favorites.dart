import 'package:drift/drift.dart';

import 'profiles.dart';
import 'vehicles.dart';

@DataClassName('DbFavorite')
class Favorites extends Table {
  TextColumn get ownerId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {ownerId, vehicleId};
}

import 'package:alquiler_vehiculos/database/database.dart';

// These tests build an old fixture from today's schema, then downgrade its marker.
// Remove v7 additions first so the actual migration recreates them.
Future<void> removeFleetSchema(AppDatabase db) async {
  await db.customStatement('ALTER TABLE profiles DROP COLUMN language_code');
  await db.customStatement('ALTER TABLE vehicles DROP COLUMN branch_id');
  await db.customStatement('ALTER TABLE vehicles DROP COLUMN reference_data');
  await db.customStatement('ALTER TABLE reservations DROP COLUMN currency');
  await db.customStatement(
    'ALTER TABLE reservations DROP COLUMN quote_context',
  );
  await db.customStatement('DROP TABLE fleet_branches');
  await db.customStatement('DROP TABLE fleet_companies');
}

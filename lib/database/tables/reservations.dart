import 'package:drift/drift.dart';

import 'profiles.dart';
import 'vehicles.dart';

/// Agreed amounts and pickup company are historical snapshots.
@DataClassName('DbReservation')
class Reservations extends Table {
  TextColumn get quoteContext => text().nullable()();
  TextColumn get currency => text().withDefault(const Constant('PEN'))();
  TextColumn get savedPaymentSnapshot => text().nullable()();

  /// Encrypted acceptance record; null for historical requests.
  TextColumn get approvalData => text().nullable()();

  /// Historical encrypted snapshot. Deleting a license must not delete history.
  TextColumn get licenseId => text().nullable()();
  TextColumn get licenseSnapshot => text().nullable()();
  TextColumn get ownerId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get id => text().withLength(min: 1, max: 160)();
  TextColumn get invoiceId => text()();
  TextColumn get customerName => text()();
  TextColumn get country => text()();
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.restrict)();
  TextColumn get vehicleName => text()();
  TextColumn get kind => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  IntColumn get days => integer()();
  IntColumn get dailyRateCents => integer()();
  IntColumn get insuranceCents => integer().withDefault(const Constant(0))();
  IntColumn get serviceFeeCents => integer().withDefault(const Constant(0))();
  IntColumn get totalCents => integer()();
  TextColumn get companyId => text()();
  TextColumn get companyName => text().nullable()();
  TextColumn get companyAddress => text().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('request_pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get paymentMethod => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {ownerId, id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {ownerId, invoiceId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) > 0 AND length(invoice_id) > 0)',
    "CHECK (customer_name LIKE 'enc:v1:%' AND country LIKE 'enc:v1:%')",
    "CHECK (kind IN ('car', 'motorcycle'))",
    'CHECK (end_date > start_date AND days BETWEEN 1 AND 90)',
    'CHECK (daily_rate_cents >= 0 AND insurance_cents >= 0 AND service_fee_cents >= 0 AND total_cents >= 0)',
    "CHECK (payment_method IS NULL OR payment_method IN ('visa', 'yape', 'plin', 'cash'))",
  ];
}

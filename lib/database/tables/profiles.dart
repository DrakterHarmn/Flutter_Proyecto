import 'package:drift/drift.dart';

/// The application currently has one local identity; reserve other IDs for later.
@DataClassName('DbProfile')
class Profiles extends Table {
  TextColumn get languageCode => text().withDefault(const Constant('es'))();
  TextColumn get savedPaymentsData => text().nullable()();
  TextColumn get id => text().withLength(min: 1, max: 255)();

  /// Encrypted JSON supplied by LocalDataCipher, never plaintext personal data.
  TextColumn get privateData => text().nullable()();
  TextColumn get theme => text().withDefault(const Constant('system'))();
  IntColumn get insuranceCents => integer().withDefault(const Constant(0))();
  IntColumn get serviceFeeCents => integer().withDefault(const Constant(0))();
  TextColumn get preferredPayment => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) > 0)',
    "CHECK (private_data IS NULL OR private_data LIKE 'enc:v1:%')",
    "CHECK (theme IN ('system', 'light', 'dark'))",
    'CHECK (insurance_cents >= 0 AND service_fee_cents >= 0)',
    "CHECK (preferred_payment IS NULL OR preferred_payment IN ('visa', 'yape', 'plin', 'cash'))",
  ];
}

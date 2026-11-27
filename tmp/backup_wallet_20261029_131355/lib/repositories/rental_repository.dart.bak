import '../models/reservation_approval.dart';
export '../models/reservation_approval.dart';
import '../models/rental_company.dart';
import '../models/solicitud_reserva.dart';
import '../models/vehiculo.dart';
import '../models/support_record.dart';
import '../models/payment_method.dart';
import '../models/driver_license.dart';

abstract interface class RentalRepository {
  Future<void> initialize(List<Vehiculo> initialVehicles);
  Future<List<Vehiculo>> vehicles();
  Future<Set<String>> favorites();
  Future<void> setFavorite(String vehicleId, bool favorite);
  Future<List<SolicitudReserva>> reservations();
  Future<SolicitudReserva> createReservation({
    required Vehiculo vehicle,
    required DateTime start,
    required DateTime end,
    required RentalCompany company,
    required String customerName,
    required String country,
    PaymentMethod? paymentMethod,
    String? licenseId,
    ReservationApproval? approval,
  });
  Future<SolicitudReserva> cancelReservation(String id);
  Future<String> theme();
  Future<void> setTheme(String theme);
  Future<PaymentMethod?> preferredPayment();
  Future<void> setPreferredPayment(PaymentMethod? method);
  Future<RentalProfile?> profile();
  Future<void> saveProfile(RentalProfile profile);
  Future<void> clearProfile();
  Future<List<DriverLicense>> driverLicenses();
  Future<DriverLicense> saveDriverLicense(DriverLicense license);
  Future<void> deleteDriverLicense(String id);
  Future<List<SupportRecord>> supportRecords();
  Future<void> saveSupportRecord(SupportRecord record);
  Future<RentalPricing> pricing();
  Future<void> savePricing(RentalPricing pricing);
  Future<CompanySearchResult> searchCompanies({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  });
  Future<void> close();
}

class RentalProfile {
  const RentalProfile({
    required this.name,
    required this.country,
    this.documentType = 'DNI',
    this.documentNumber = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.licenseNumber = '',
    this.licenseCategory = '',
    this.licenseRestrictions = '',
    this.licenseIssuedAt,
    this.licenseExpiresAt,
    this.licenseFrontPath,
    this.licenseBackPath,
  });
  final String name, country;
  final String documentType, documentNumber, phone, email, address;
  final String licenseNumber, licenseCategory, licenseRestrictions;
  final DateTime? licenseIssuedAt, licenseExpiresAt;
  final String? licenseFrontPath, licenseBackPath;
}

class RentalPricing {
  const RentalPricing({this.insuranceCents = 0, this.serviceFeeCents = 0});
  final int insuranceCents;
  final int serviceFeeCents;

  double get insurance => insuranceCents / 100;
  double get serviceFee => serviceFeeCents / 100;
}

class CompanySearchResult {
  const CompanySearchResult({
    required this.companies,
    required this.fromCache,
    this.notice,
  });
  final List<RentalCompany> companies;
  final bool fromCache;
  final String? notice;
}

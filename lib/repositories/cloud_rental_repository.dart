import 'dart:async';

import '../models/vehiculo.dart';
import '../models/solicitud_reserva.dart';
import '../models/rental_company.dart';
import '../models/payment_method.dart';
import '../models/driver_license.dart';
import '../models/support_record.dart';
import '../services/account_cloud_store.dart';
import 'rental_repository.dart';
import 'drift_rental_repository.dart';

/// Online writes with a local encrypted read cache. Revision checks prevent
/// a stale device from silently overwriting another device's accepted operation.
class CloudRentalRepository implements RentalRepository {
  CloudRentalRepository({required this.local, required this.cloud});
  final DriftRentalRepository local;
  final AccountCloudStore cloud;
  Future<void> _queue = Future.value();
  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  /// Última revisión de la nube que este dispositivo conoce. Permite guardar
  /// sin descargar la cuenta completa antes de cada cambio.
  int? _revision;

  Future<AccountCopy> _pull() async {
    var copy = await cloud.read();
    if (copy == null) {
      final data = await local.exportAccount();
      try {
        await cloud.write(data, 0);
        copy = AccountCopy(1, data);
      } on AccountConflict {
        copy = await cloud.read();
      }
    }
    if (copy == null) {
      throw StateError('No se pudo preparar la copia de tu cuenta.');
    }
    await local.importAccount(copy.data);
    _revision = copy.revision;
    return copy;
  }

  Future<void> synchronize() => _serial(() async {
    await _pull();
  });

  /// Aplica un cambio local y lo sube con la revisión conocida. Si otro
  /// dispositivo cambió la cuenta (conflicto), trae su versión y reintenta
  /// una sola vez. Cualquier fallo deshace el cambio local.
  Future<T> _change<T>(Future<T> Function() action) => _serial(() async {
    _revision ?? await _pull();
    final snapshot = await local.exportAccount();
    try {
      return await _apply(action);
    } on AccountConflict {
      await local.importAccount(snapshot);
      await _pull();
      final fresh = await local.exportAccount();
      try {
        return await _apply(action);
      } catch (_) {
        await local.importAccount(fresh);
        rethrow;
      }
    } catch (_) {
      await local.importAccount(snapshot);
      rethrow;
    }
  });

  Future<T> _apply<T>(Future<T> Function() action) async {
    final result = await action();
    await cloud.write(await local.exportAccount(), _revision!);
    _revision = _revision! + 1;
    return result;
  }

  @override
  Future<void> initialize(List<Vehiculo> v) async {
    await local.initialize(v);
    await synchronize();
  }

  @override
  Future<List<Vehiculo>> vehicles() => local.vehicles();
  // Datos públicos de las empresas: se guardan en local sin escribir en la nube.
  @override
  Future<void> replaceCompanyVehicles(List<Vehiculo> v) =>
      _serial(() => local.replaceCompanyVehicles(v));
  @override
  Future<Set<String>> favorites() => local.favorites();
  @override
  Future<void> setFavorite(String id, bool value) =>
      _change(() => local.setFavorite(id, value));
  @override
  Future<List<SolicitudReserva>> reservations() => local.reservations();
  @override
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
    RegisteredPayment? registeredPayment,
  }) => _change(
    () => local.createReservation(
      vehicle: vehicle,
      start: start,
      end: end,
      company: company,
      customerName: customerName,
      country: country,
      paymentMethod: paymentMethod,
      licenseId: licenseId,
      approval: approval,
      registeredPayment: registeredPayment,
    ),
  );
  @override
  Future<SolicitudReserva> cancelReservation(String id) async {
    return _change(() => local.cancelReservation(id));
  }

  @override
  Future<SolicitudReserva> completeReservation(String id) =>
      _change(() => local.completeReservation(id));

  @override
  Future<String> language() => local.language();
  @override
  Future<void> setLanguage(String code) =>
      _change(() => local.setLanguage(code));
  @override
  Future<String> theme() => local.theme();
  @override
  Future<void> setTheme(String v) => _change(() => local.setTheme(v));
  @override
  Future<PaymentMethod?> preferredPayment() => local.preferredPayment();
  @override
  Future<void> setPreferredPayment(PaymentMethod? v) =>
      _change(() => local.setPreferredPayment(v));
  @override
  Future<List<RegisteredPayment>> registeredPayments() =>
      local.registeredPayments();
  @override
  Future<void> saveRegisteredPayment(RegisteredPayment v) =>
      _change(() => local.saveRegisteredPayment(v));
  @override
  Future<void> deleteRegisteredPayment(PaymentMethod v) =>
      _change(() => local.deleteRegisteredPayment(v));
  @override
  Future<RentalProfile?> profile() => local.profile();
  @override
  Future<void> saveProfile(RentalProfile v) =>
      _change(() => local.saveProfile(v));
  @override
  Future<void> clearProfile() => _change(local.clearProfile);
  @override
  Future<List<DriverLicense>> driverLicenses() => local.driverLicenses();
  @override
  Future<DriverLicense> saveDriverLicense(DriverLicense v) =>
      _change(() => local.saveDriverLicense(v));
  @override
  Future<void> deleteDriverLicense(String v) =>
      _change(() => local.deleteDriverLicense(v));
  @override
  Future<List<SupportRecord>> supportRecords() => local.supportRecords();
  @override
  Future<void> saveSupportRecord(SupportRecord v) =>
      _change(() => local.saveSupportRecord(v));
  @override
  Future<RentalPricing> pricing() => local.pricing();
  @override
  Future<void> savePricing(RentalPricing v) =>
      _change(() => local.savePricing(v));
  @override
  Future<List<CatalogCompany>> companyCatalog() => local.companyCatalog();
  @override
  Future<CatalogCompany> saveCatalogCompany(CatalogCompany v) =>
      _change(() => local.saveCatalogCompany(v));
  @override
  Future<void> deleteCatalogCompany(String id) =>
      _change(() => local.deleteCatalogCompany(id));
  @override
  Future<CompanySearchResult> searchCompanies({
    required double latitude,
    required double longitude,
    required String kind,
    required int radiusMeters,
  }) => local.searchCompanies(
    latitude: latitude,
    longitude: longitude,
    kind: kind,
    radiusMeters: radiusMeters,
  );
  @override
  Future<void> close() async {
    await _queue;
    await local.close();
  }
}

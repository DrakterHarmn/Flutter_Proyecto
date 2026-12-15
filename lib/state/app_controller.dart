import '../l10n/app_strings.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../data/usuario.dart';
import '../models/rental_company.dart';
import '../models/solicitud_reserva.dart';
import '../models/vehiculo.dart';
import '../models/support_record.dart';
import '../repositories/drift_rental_repository.dart';
import '../repositories/cloud_rental_repository.dart';
import '../repositories/rental_repository.dart';
import '../models/payment_method.dart';
import '../models/driver_license.dart';
import '../services/app_analytics.dart';
import '../services/company_fleet_store.dart';

class AppController extends ChangeNotifier {
  AppController({
    RentalRepository? repository,
    this.usuario = usuarioPrueba,
    AppAnalytics? analytics,
    this.signOut,
    this.fleetStore,
    this.ownerId = 'guest',
  }) : _repository =
           repository ?? DriftRentalRepository(seedVerifiedFleet: true),
       analytics = analytics ?? AppAnalytics();
  final AppAnalytics analytics;
  final Future<void> Function()? signOut;

  /// Cuenta activa; separa los datos guardados solo en este dispositivo.
  final String ownerId;
  final RentalRepository _repository;

  /// Flota que las empresas publican desde su panel (null sin cuenta en la nube).
  final CompanyFleetStore? fleetStore;

  /// Lee la flota publicada por las empresas y la suma al catálogo local.
  /// Sin conexión se conserva la última copia guardada.
  Future<void> refreshCompanyFleet() async {
    final store = fleetStore;
    if (store == null) return;
    try {
      final published = await store.publishedVehicles();
      final list = [
        for (final v in published)
          v.toVehiculo(
            companyName: companyCatalog
                .where((c) => c.id == v.branchId)
                .firstOrNull
                ?.name,
            branchName: companyCatalog
                .where((c) => c.id == v.branchId)
                .firstOrNull
                ?.branchName,
          ),
      ];
      await _repository.replaceCompanyVehicles(list);
      vehiculos = await _repository.vehicles();
      notifyListeners();
    } catch (_) {
      // Se mantiene la flota local; el panel de empresa muestra sus errores.
    }
  }

  final Usuario usuario;
  Usuario get displayUser => Usuario(
    nombre: perfil?.name.trim().isNotEmpty == true
        ? perfil!.name
        : usuario.nombre,
    correo: usuario.correo,
    fotoPath: perfil == null
        ? usuario.fotoPath
        : perfil!.avatarData.isEmpty
        ? null
        : perfil!.avatarData,
  );
  bool get cloudEnabled => _repository is CloudRentalRepository;
  bool synchronizing = false;
  Future<void> synchronizeAccount() async {
    if (_repository is! CloudRentalRepository || synchronizing) return;
    synchronizing = true;
    notifyListeners();
    try {
      await _repository.synchronize();
      // Recarga en silencio: no vuelve a la pantalla de carga ni vacía la
      // lista, así la pestaña y la pantalla abiertas se conservan al volver.
      await _loadData();
      await refreshCompanyFleet();
      error = null;
    } finally {
      synchronizing = false;
      notifyListeners();
    }
  }

  List<Vehiculo> vehiculos = const [];
  List<SolicitudReserva> reservas = const [];
  Set<String> favoritos = <String>{};
  List<RentalCompany> empresas = const [];
  List<CatalogCompany> companyCatalog = const [];
  RentalCompany? empresaSeleccionada;
  RentalProfile? perfil;
  RentalPricing tarifas = const RentalPricing();
  PaymentMethod? metodoPagoPreferido;
  List<RegisteredPayment> registeredPayments = const [];
  List<RegisteredPayment> get availablePayments =>
      registeredPayments.where((a) => a.validationError() == null).toList();
  List<DriverLicense> licencias = const [];
  String tipoBusqueda = 'car';
  int radioBusqueda = 3000;
  String languageCode = 'es';

  /// Cambia el idioma al instante y lo guarda en segundo plano; si no se
  /// puede guardar, vuelve al anterior.
  Future<void> changeLanguage(String code) async {
    final previous = languageCode;
    languageCode = code;
    AppStrings.locale.value = Locale(code);
    notifyListeners();
    try {
      await _repository.setLanguage(code);
    } catch (_) {
      languageCode = previous;
      AppStrings.locale.value = Locale(previous);
      notifyListeners();
      rethrow;
    }
  }

  String themeMode = 'system';
  String? error;
  String? avisoBusqueda;
  String? errorReservas;
  bool reservasCargando = false;
  Future<void>? _reservationRead;
  bool cargando = true, buscandoEmpresas = false;
  double? latitude, longitude;

  static const marcas = <String>[
    'Popular',
    'Toyota',
    'Jeep',
    'Tesla',
    'Ford',
    'Hyundai',
    'Infiniti',
    'Dacia',
    'Motos',
  ];

  List<String> get marcasDisponibles {
    final brands =
        vehiculos
            .where((v) => v.tipo == 'car')
            .map((v) => v.marca)
            .toSet()
            .toList()
          ..sort();
    return [
      'Popular',
      ...brands,
      if (vehiculos.any((v) => v.tipo == 'motorcycle')) 'Motos',
    ];
  }

  List<Vehiculo> filtrar({String marca = 'Popular', String query = ''}) =>
      vehiculos.where((vehicle) {
        final categoryMatch =
            marca == 'Popular' ||
            (marca == 'Motos'
                ? vehicle.tipo == 'motorcycle'
                : vehicle.marca == marca);
        final text = query.trim().toLowerCase();
        final textMatch =
            text.isEmpty ||
            '${vehicle.nombre} ${vehicle.marca} ${vehicle.categoria}'
                .toLowerCase()
                .contains(text);
        return categoryMatch && textMatch;
      }).toList();

  List<Vehiculo> get vehiculosFavoritos =>
      vehiculos.where((vehicle) => favoritos.contains(vehicle.id)).toList();

  static const catalogoDemo = <Vehiculo>[
    Vehiculo(
      id: 'car-corolla',
      nombre: 'Toyota Corolla',
      marca: 'Toyota',
      categoria: 'Sedan',
      tipo: 'car',
      precioDiario: 140,
      imagen: 'assets/autos/corolla.jpg',
      transmision: 'Automatic',
      asientos: 5,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'car-wrangler',
      nombre: 'Jeep Wrangler',
      marca: 'Jeep',
      categoria: 'SUV',
      tipo: 'car',
      precioDiario: 260,
      imagen: 'assets/autos/wrangler.jpg',
      transmision: 'Manual',
      asientos: 5,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'car-tesla',
      nombre: 'Tesla Model 3',
      marca: 'Tesla',
      categoria: 'Electric',
      tipo: 'car',
      precioDiario: 380,
      imagen: 'assets/autos/tesla.jpg',
      transmision: 'Automatic',
      asientos: 5,
      combustible: 'Electric',
    ),
    Vehiculo(
      id: 'car-mustang',
      nombre: 'Ford Mustang',
      marca: 'Ford',
      categoria: 'Sport',
      tipo: 'car',
      precioDiario: 340,
      imagen: 'assets/autos/ford.jpg',
      transmision: 'Automatic',
      asientos: 4,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'car-i10',
      nombre: 'Hyundai i10',
      marca: 'Hyundai',
      categoria: 'City',
      tipo: 'car',
      precioDiario: 110,
      imagen: 'assets/autos/hyundai.jpg',
      transmision: 'Manual',
      asientos: 5,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'car-qx50',
      nombre: 'Infiniti QX50',
      marca: 'Infiniti',
      categoria: 'SUV',
      tipo: 'car',
      precioDiario: 420,
      imagen: 'assets/autos/infiniti.jpg',
      transmision: 'Automatic',
      asientos: 5,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'car-duster',
      nombre: 'Dacia Duster',
      marca: 'Dacia',
      categoria: 'SUV',
      tipo: 'car',
      precioDiario: 190,
      imagen: 'assets/autos/dacia.jpg',
      transmision: 'Manual',
      asientos: 5,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'moto-scooter',
      nombre: 'Scooter urbana 150',
      marca: 'Urbana',
      categoria: 'Scooter',
      tipo: 'motorcycle',
      precioDiario: 65,
      imagen: 'assets/motos/scooter-urbana-150.png',
      cilindradaCc: 150,
      transmision: 'Automatic',
      asientos: 2,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'moto-street',
      nombre: 'Moto urbana 200',
      marca: 'Street',
      categoria: 'Street',
      tipo: 'motorcycle',
      precioDiario: 85,
      imagen: 'assets/motos/moto-street-200.png',
      cilindradaCc: 200,
      transmision: 'Manual',
      asientos: 2,
      combustible: 'Gasoline',
    ),
    Vehiculo(
      id: 'moto-adventure',
      nombre: 'Moto adventure 300',
      marca: 'Adventure',
      categoria: 'Adventure',
      tipo: 'motorcycle',
      precioDiario: 125,
      imagen: 'assets/motos/moto-adventure-300.png',
      cilindradaCc: 300,
      transmision: 'Manual',
      asientos: 2,
      combustible: 'Gasoline',
    ),
  ];

  Future<void> inicializar() async {
    cargando = true;
    error = null;
    vehiculos = const [];
    notifyListeners();
    try {
      await _repository.initialize(catalogoDemo);
      await _loadData();
      unawaited(refreshCompanyFleet());
    } catch (exception) {
      vehiculos = const [];
      reservas = const [];
      favoritos = {};
      licencias = const [];
      companyCatalog = const [];
      error =
          'No se pudieron preparar los datos de tu cuenta. Comprueba internet y Firestore: $exception';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  /// Lee todo del repositorio y reemplaza los datos solo cuando la lectura
  /// termina, para que la interfaz nunca quede vacía a mitad de camino.
  Future<void> _loadData() async {
    final loadedVehicles = await _repository.vehicles();
    await refreshReservations();
    if (errorReservas != null) throw StateError(errorReservas!);
    final loadedFavorites = await _repository.favorites();
    final loadedTheme = await _repository.theme();
    final loadedLanguage = await _repository.language();
    final loadedProfile = await _repository.profile();
    final loadedLicenses = await _repository.driverLicenses();
    final loadedPricing = await _repository.pricing();
    final loadedPayment = await _repository.preferredPayment();
    final loadedAccounts = await _repository.registeredPayments();
    final loadedCatalog = await _repository.companyCatalog();
    vehiculos = loadedVehicles;
    favoritos = loadedFavorites;
    themeMode = loadedTheme;
    languageCode = loadedLanguage;
    AppStrings.locale.value = Locale(languageCode);
    perfil = loadedProfile;
    licencias = loadedLicenses;
    tarifas = loadedPricing;
    metodoPagoPreferido = loadedPayment;
    registeredPayments = loadedAccounts;
    companyCatalog = loadedCatalog;
  }

  /// El corazón cambia al instante; si no se puede guardar, se revierte.
  Future<void> alternarFavorito(String id) async {
    final shouldSave = !favoritos.contains(id);
    final previous = favoritos;
    favoritos = {...favoritos};
    if (shouldSave) {
      favoritos.add(id);
    } else {
      favoritos.remove(id);
    }
    error = null;
    notifyListeners();
    try {
      await _repository.setFavorite(id, shouldSave);
      unawaited(analytics.favoriteChanged(id, shouldSave));
    } catch (exception) {
      favoritos = previous;
      error = 'No se pudo guardar el favorito en este dispositivo: $exception';
    }
    notifyListeners();
  }

  Future<void> refreshReservations() => _reservationRead ??= _readReservations()
      .whenComplete(() => _reservationRead = null);

  Future<void> _readReservations() async {
    if (reservasCargando) return;
    reservasCargando = true;
    errorReservas = null;
    notifyListeners();
    try {
      reservas = await _repository.reservations();
      if (kDebugMode) {
        debugPrint('Reservas locales recuperadas: ${reservas.length}');
      }
      error = null;
    } catch (exception) {
      errorReservas = 'No se pudieron leer las reservas del almacenamiento de este dispositivo. Vuelve a intentarlo.';
      error = errorReservas;
    } finally {
      reservasCargando = false;
    }
    notifyListeners();
  }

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
  }) async {
    final reading = _reservationRead;
    if (reading != null) await reading;
    if (approval == null) {
      throw StateError(
        'Revisa y acepta el resumen, las condiciones y el importe antes de confirmar.',
      );
    }
    final saved = await _repository.createReservation(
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
    );
    reservas = [saved, ...reservas.where((item) => item.id != saved.id)];
    unawaited(analytics.reservationSaved(saved.tipo, saved.dias));
    errorReservas = null;
    error = null;
    notifyListeners();
    return saved;
  }

  Future<void> cancelReservation(String id) async {
    final reading = _reservationRead;
    if (reading != null) await reading;
    final changed = await _repository.cancelReservation(id);
    unawaited(analytics.reservationCancelled());
    reservas = reservas.map((item) => item.id == id ? changed : item).toList();
    notifyListeners();
  }

  /// Se llama al registrar la devolución: la reserva pasa al historial.
  Future<void> completeReservation(String id) async {
    final reading = _reservationRead;
    if (reading != null) await reading;
    final changed = await _repository.completeReservation(id);
    reservas = reservas.map((item) => item.id == id ? changed : item).toList();
    notifyListeners();
  }

  /// Pide a la pantalla principal mostrar la pestaña Reservas (por ejemplo,
  /// al terminar una reserva) y resaltar la solicitud indicada.
  final reservationsRequest = ValueNotifier<String?>(null);
  void showReservations({String? highlight}) {
    reservationsRequest.value = null;
    reservationsRequest.value = highlight ?? '';
  }

  Future<void> saveProfile(RentalProfile value) async {
    await _repository.saveProfile(value);
    perfil = value;
    notifyListeners();
  }

  Future<void> clearProfile() async {
    await _repository.clearProfile();
    perfil = null;
    notifyListeners();
  }

  Future<List<SupportRecord>> supportRecords() => _repository.supportRecords();

  Future<void> refreshLicenses() async {
    licencias = await _repository.driverLicenses();
    notifyListeners();
  }

  Future<DriverLicense> saveLicense(DriverLicense license) async {
    final saved = await _repository.saveDriverLicense(license);
    await refreshLicenses();
    return saved;
  }

  Future<void> deleteLicense(String id) async {
    await _repository.deleteDriverLicense(id);
    await refreshLicenses();
  }

  Future<void> saveSupportRecord(SupportRecord record) =>
      _repository.saveSupportRecord(record);

  /// El tema cambia al instante; se guarda en segundo plano y, si falla,
  /// vuelve al anterior.
  Future<void> changeTheme(String value) async {
    final previous = themeMode;
    themeMode = value;
    error = null;
    notifyListeners();
    try {
      await _repository.setTheme(value);
    } catch (exception) {
      themeMode = previous;
      error = 'No se pudo guardar el tema en este dispositivo: $exception';
    }
    notifyListeners();
  }

  Future<void> savePricing(RentalPricing value) async {
    await _repository.savePricing(value);
    tarifas = value;
    notifyListeners();
  }

  Future<void> refreshRegisteredPayments() async {
    registeredPayments = await _repository.registeredPayments();
    metodoPagoPreferido = await _repository.preferredPayment();
    notifyListeners();
  }

  Future<void> saveRegisteredPayment(RegisteredPayment account) async {
    await _repository.saveRegisteredPayment(account);
    await refreshRegisteredPayments();
  }

  Future<void> deleteRegisteredPayment(PaymentMethod method) async {
    await _repository.deleteRegisteredPayment(method);
    await refreshRegisteredPayments();
  }

  Future<void> changePreferredPayment(PaymentMethod? method) async {
    await _repository.setPreferredPayment(method);
    metodoPagoPreferido = method;
    notifyListeners();
  }

  Future<void> refreshCompanyCatalog() async {
    companyCatalog = await _repository.companyCatalog();
    notifyListeners();
  }

  Future<CatalogCompany> saveCatalogCompany(CatalogCompany company) async {
    final saved = await _repository.saveCatalogCompany(company);
    await refreshCompanyCatalog();
    return saved;
  }

  Future<void> deleteCatalogCompany(String id) async {
    await _repository.deleteCatalogCompany(id);
    empresas = empresas.where((c) => c.id != id).toList();
    if (empresaSeleccionada?.id == id) empresaSeleccionada = null;
    await refreshCompanyCatalog();
  }

  Future<List<RentalCompany>> searchCompanyCatalog({
    required double lat,
    required double lng,
    required String kind,
    int radius = 3000,
  }) async {
    latitude = lat;
    longitude = lng;
    tipoBusqueda = kind;
    radioBusqueda = radius;
    avisoBusqueda = null;
    error = null;
    try {
      companyCatalog = await _repository.companyCatalog();
      empresas =
          companyCatalog
              .where((c) => c.kinds.contains(kind))
              .map(
                (c) => c.asPickup(kind, fromLatitude: lat, fromLongitude: lng),
              )
              .where((c) => c.distanceMeters <= radius)
              .toList()
            ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    } catch (_) {
      empresas = [];
      avisoBusqueda = 'No se pudo leer el catálogo. Vuelve a intentarlo.';
    }
    notifyListeners();
    return empresas;
  }

  Future<List<RentalCompany>> searchCompanies({
    required double lat,
    required double lng,
    required String kind,
    int radius = 8000,
  }) async {
    if (buscandoEmpresas) return empresas;
    final sameSearch =
        latitude == lat &&
        longitude == lng &&
        tipoBusqueda == kind &&
        radioBusqueda == radius;
    latitude = lat;
    longitude = lng;
    tipoBusqueda = kind;
    radioBusqueda = radius;
    if (!sameSearch) empresas = [];
    buscandoEmpresas = true;
    avisoBusqueda = null;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.searchCompanies(
        latitude: lat,
        longitude: lng,
        kind: kind,
        radiusMeters: radius,
      );
      empresas = result.companies;
      unawaited(
        analytics.companySearchCompleted(kind, radius, empresas.length),
      );
      avisoBusqueda = result.notice;
      error = result.notice;
    } catch (exception) {
      avisoBusqueda =
          'No se pudo buscar. Revisa la conexión e inténtalo de nuevo.';
      error = '$avisoBusqueda $exception';
    } finally {
      buscandoEmpresas = false;
      notifyListeners();
    }
    return empresas;
  }

  void selectCompany(RentalCompany company) {
    empresaSeleccionada = company;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_repository.close());
    reservationsRequest.dispose();
    super.dispose();
  }
}

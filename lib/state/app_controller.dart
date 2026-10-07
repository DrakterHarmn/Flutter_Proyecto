import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/usuario.dart';
import '../models/rental_company.dart';
import '../models/solicitud_reserva.dart';
import '../models/vehiculo.dart';
import '../models/support_record.dart';
import '../repositories/local_rental_repository.dart';
import '../repositories/rental_repository.dart';

class AppController extends ChangeNotifier {
  AppController({RentalRepository? repository, this.usuario = usuarioPrueba})
    : _repository = repository ?? LocalRentalRepository();
  final RentalRepository _repository;
  final Usuario usuario;

  List<Vehiculo> vehiculos = const [];
  List<SolicitudReserva> reservas = const [];
  Set<String> favoritos = <String>{};
  List<RentalCompany> empresas = const [];
  RentalCompany? empresaSeleccionada;
  RentalProfile? perfil;
  RentalPricing tarifas = const RentalPricing();
  String tipoBusqueda = 'car';
  int radioBusqueda = 3000;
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
    if (vehiculos.isEmpty) vehiculos = catalogoDemo;
    notifyListeners();
    try {
      await _repository.initialize(catalogoDemo);
      vehiculos = await _repository.vehicles();
      await refreshReservations();
      favoritos = await _repository.favorites();
      themeMode = await _repository.theme();
      perfil = await _repository.profile();
      tarifas = await _repository.pricing();
    } catch (exception) {
      error =
          'No se pudieron leer los datos guardados en este teléfono: $exception';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> alternarFavorito(String id) async {
    final shouldSave = !favoritos.contains(id);
    try {
      await _repository.setFavorite(id, shouldSave);
      favoritos = {...favoritos};
      if (shouldSave) {
        favoritos.add(id);
      } else {
        favoritos.remove(id);
      }
      error = null;
    } catch (exception) {
      error = 'No se pudo guardar el favorito en este teléfono: $exception';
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
      errorReservas = 'No se pudieron leer las reservas del almacenamiento de este teléfono. Vuelve a intentarlo.';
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
  }) async {
    final reading = _reservationRead;
    if (reading != null) await reading;
    final saved = await _repository.createReservation(
      vehicle: vehicle,
      start: start,
      end: end,
      company: company,
      customerName: customerName,
      country: country,
    );
    reservas = [saved, ...reservas.where((item) => item.id != saved.id)];
    errorReservas = null;
    error = null;
    notifyListeners();
    return saved;
  }

  Future<void> cancelReservation(String id) async {
    final reading = _reservationRead;
    if (reading != null) await reading;
    final changed = await _repository.cancelReservation(id);
    reservas = reservas.map((item) => item.id == id ? changed : item).toList();
    notifyListeners();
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

  Future<void> saveSupportRecord(SupportRecord record) =>
      _repository.saveSupportRecord(record);

  Future<void> changeTheme(String value) async {
    try {
      await _repository.setTheme(value);
      themeMode = value;
      error = null;
    } catch (exception) {
      error = 'No se pudo guardar el tema en este teléfono: $exception';
    }
    notifyListeners();
  }

  Future<void> savePricing(RentalPricing value) async {
    await _repository.savePricing(value);
    tarifas = value;
    notifyListeners();
  }

  Future<List<RentalCompany>> searchCompanies({
    required double lat,
    required double lng,
    required String kind,
    int radius = 8000,
  }) async {
    latitude = lat;
    longitude = lng;
    tipoBusqueda = kind;
    radioBusqueda = radius;
    empresas = [];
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
    super.dispose();
  }
}

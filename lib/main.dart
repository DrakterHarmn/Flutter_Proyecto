import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:url_launcher/url_launcher.dart';

import 'app_data.dart';
import 'features/web/portal_webview_screen.dart';

const _initialLima = ll.LatLng(-12.121, -77.03);

void main() => runApp(const RentaApp());

class RentaApp extends StatefulWidget {
  const RentaApp({super.key});
  @override
  State<RentaApp> createState() => _RentaAppState();
}

class _RentaAppState extends State<RentaApp> {
  late final AppController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AppController()..inicializar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => MaterialApp(
      title: 'Renta Autos',
      debugShowCheckedModeBanner: false,
      themeMode: switch (_controller.themeMode) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      },
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: _AppScope(controller: _controller, child: const AppGate()),
    ),
  );
}

ThemeData _buildTheme(Brightness brightness) => ThemeData(
  brightness: brightness,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF3B3FA8),
    brightness: brightness,
  ),
  useMaterial3: true,
  scaffoldBackgroundColor: brightness == Brightness.dark
      ? const Color(0xFF11122A)
      : const Color(0xFFF5F6FB),
);

class _AppScope extends InheritedNotifier<AppController> {
  const _AppScope({required AppController controller, required super.child})
    : super(notifier: controller);
  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AppScope>()!.notifier!;
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});
  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    if (app.cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (app.vehiculos.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Servicio de prueba desconectado',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(app.error ?? 'Inicia el servicio Renta Autos en la PC.'),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: app.inicializar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return const InicioScreen();
  }
}

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});
  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  int _index = 0;
  static const _titles = [
    'Inicio',
    'Cerca de ti',
    'Reservas',
    'Favoritos',
    'Perfil',
  ];
  @override
  Widget build(BuildContext context) {
    final pages = [
      const CatalogoScreen(),
      const CompanyMapScreen(),
      const ReservasScreen(),
      const FavoritosScreen(),
      const PerfilScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_index],
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Abrir portal web',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PortalWebViewScreen()),
            ),
            icon: const Icon(Icons.open_in_browser),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.directions_car_filled),
                title: Text(
                  'Renta Autos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              for (var i = 0; i < _titles.length; i++)
                ListTile(
                  leading: Icon(
                    [
                      Icons.home_outlined,
                      Icons.map_outlined,
                      Icons.calendar_month_outlined,
                      Icons.favorite_border,
                      Icons.person_outline,
                    ][i],
                  ),
                  title: Text(_titles[i]),
                  selected: _index == i,
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _index = i);
                  },
                ),
              const Spacer(),
              const ListTile(
                leading: Icon(Icons.storage_outlined),
                title: Text(
                  'Datos alojados en el servicio de la PC',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Reservas',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});
  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  String _brand = 'Popular';
  final _search = TextEditingController();
  DateTimeRange? _dates;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    final vehicles = app.filtrar(marca: _brand, query: _search.text);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hola, viajero',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
              ),
              const Text('Encuentra autos y motos de alquiler cerca de ti.'),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar modelo, marca o categoria',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dates == null
                          ? 'Selecciona fechas en el detalle del vehiculo'
                          : '${_date(_dates!.start)} - ${_date(_dates!.end)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final now = DateUtils.dateOnly(DateTime.now());
                      final chosen = await showDateRangePicker(
                        context: context,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                        initialDateRange: _dates,
                      );
                      if (chosen != null) setState(() => _dates = chosen);
                    },
                    icon: const Icon(Icons.calendar_month, size: 18),
                    label: const Text('Fechas'),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            scrollDirection: Axis.horizontal,
            itemCount: AppController.marcas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final brand = AppController.marcas[index];
              return ChoiceChip(
                label: Text(brand == 'Motos' ? 'Motos' : brand),
                selected: _brand == brand,
                onSelected: (_) => setState(() => _brand = brand),
              );
            },
          ),
        ),
        Expanded(
          child: vehicles.isEmpty
              ? const Center(
                  child: Text('No encontramos vehiculos con esos filtros.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 22),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) =>
                      VehicleCard(vehicle: vehicles[index]),
                ),
        ),
      ],
    );
  }
}

class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.vehicle});
  final Vehiculo vehicle;
  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    final favorite = app.favoritos.contains(vehicle.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetalleScreen(vehicle: vehicle)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            children: [
              Hero(
                tag: vehicle.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    width: 104,
                    height: 86,
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    child: vehicle.imagen.isNotEmpty
                        ? Image.asset(
                            vehicle.imagen,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.directions_car, size: 42),
                          )
                        : Icon(
                            Icons.two_wheeler,
                            size: 46,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.categoria.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      vehicle.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${vehicle.marca} · ${vehicle.asientos} plazas · ${vehicle.transmision}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'S/ ${vehicle.precioDiario.toStringAsFixed(0)} / dia',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: favorite
                    ? 'Quitar de favoritos'
                    : 'Guardar en favoritos',
                onPressed: () async {
                  await app.alternarFavorito(vehicle.id);
                  if (context.mounted && app.error != null)
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(app.error!)));
                },
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? Colors.redAccent : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetalleScreen extends StatelessWidget {
  const DetalleScreen({super.key, required this.vehicle});
  final Vehiculo vehicle;
  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    final favorite = app.favoritos.contains(vehicle.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del vehiculo'),
        actions: [
          IconButton(
            onPressed: () => app.alternarFavorito(vehicle.id),
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_border,
              color: favorite ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Hero(
            tag: vehicle.id,
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(22),
              ),
              child: vehicle.imagen.isNotEmpty
                  ? Image.asset(vehicle.imagen, fit: BoxFit.contain)
                  : Icon(
                      Icons.two_wheeler,
                      size: 100,
                      color: Theme.of(context).colorScheme.primary,
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            vehicle.nombre,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          Text('${vehicle.categoria} · ${vehicle.marca}'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.people_outline),
                label: Text('${vehicle.asientos} plazas'),
              ),
              Chip(
                avatar: const Icon(Icons.settings_outlined),
                label: Text(vehicle.transmision),
              ),
              Chip(
                avatar: const Icon(Icons.local_gas_station_outlined),
                label: Text(vehicle.combustible),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cotizacion referencial',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('S/ ${vehicle.precioDiario.toStringAsFixed(2)} por dia'),
                  const Text(
                    'La empresa confirma disponibilidad y precio final al recibir la solicitud.',
                  ),
                  const Divider(),
                  const Text(
                    'La solicitud queda pendiente; este prototipo no cobra ni confirma el alquiler.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => _book(context, app),
            icon: const Icon(Icons.calendar_month),
            label: const Text('Fechas y empresa de recojo'),
          ),
        ],
      ),
    );
  }

  Future<void> _book(BuildContext context, AppController app) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(
        start: today.add(const Duration(days: 1)),
        end: today.add(const Duration(days: 4)),
      ),
    );
    if (range == null || !context.mounted) return;
    if (range.duration.inDays < 1 || range.duration.inDays > 90) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El alquiler debe durar de 1 a 90 dias.')),
      );
      return;
    }
    final company = await Navigator.push<RentalCompany>(
      context,
      MaterialPageRoute(builder: (_) => const CompanyPickerScreen()),
    );
    if (company == null || !context.mounted) return;
    final quote = vehicle.precioDiario * range.duration.inDays;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enviar solicitud de alquiler'),
        content: Text(
          '${company.name}\n${company.address}\n\n${range.duration.inDays} dia(s) · estimado S/ ${quote.toStringAsFixed(2)}. Se guardara en el servidor de prueba de la PC y quedara pendiente de confirmacion de la empresa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enviar solicitud'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await app.createReservation(
        vehicle: vehicle,
        start: range.start,
        end: range.end,
        company: company,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Solicitud guardada en el servicio de la PC. No es una reserva confirmada.',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (error) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar la solicitud: $error')),
        );
    }
  }
}

class CompanyMapScreen extends StatelessWidget {
  const CompanyMapScreen({super.key});
  @override
  Widget build(BuildContext context) => const CompanySearchMap();
}

class CompanyPickerScreen extends StatelessWidget {
  const CompanyPickerScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Empresa de recojo')),
    body: const CompanySearchMap(selectOnTap: true),
  );
}

class CompanySearchMap extends StatefulWidget {
  const CompanySearchMap({super.key, this.selectOnTap = false});
  final bool selectOnTap;
  @override
  State<CompanySearchMap> createState() => _CompanySearchMapState();
}

Future<void> _openOsmElement(String osmId) async {
  if (!RegExp(r'^(node|way|relation)/\d+$').hasMatch(osmId)) return;
  await launchUrl(
    Uri.https('www.openstreetmap.org', '/$osmId'),
    mode: LaunchMode.externalApplication,
  );
}

Future<void> _openOsmCopyright() async {
  await launchUrl(
    Uri.https('www.openstreetmap.org', '/copyright'),
    mode: LaunchMode.externalApplication,
  );
}

class _CompanySearchMapState extends State<CompanySearchMap> {
  final MapController _map = MapController();
  ll.LatLng _center = _initialLima;
  String _kind = 'car';
  int _radius = 8000;
  bool _gettingLocation = false;

  Future<void> _useCurrentLocation(AppController app) async {
    setState(() => _gettingLocation = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception(
          'Activa la ubicacion del dispositivo para buscar cerca de ti.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception(
          'Se necesita permiso de ubicacion mientras usas la app.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _center = ll.LatLng(position.latitude, position.longitude);
      _map.move(_center, 14);
      await _search(app);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  Future<void> _search(AppController app) async {
    await app.searchCompanies(
      lat: _center.latitude,
      lng: _center.longitude,
      kind: _kind,
      radius: _radius,
    );
    if (mounted && app.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(app.error!)));
    }
  }

  void _selectCompany(AppController app, RentalCompany company) {
    app.selectCompany(company);
    if (widget.selectOnTap) {
      Navigator.pop(context, company);
    } else {
      _openOsmElement(company.id);
    }
  }

  List<Marker> _markers(AppController app) => app.empresas.map((company) {
    final icon = _kind == 'car' ? Icons.directions_car : Icons.two_wheeler;
    return Marker(
      point: ll.LatLng(company.latitude, company.longitude),
      width: 46,
      height: 48,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: () => _selectCompany(app, company),
        child: Icon(
          Icons.location_on,
          size: 44,
          color: Theme.of(context).colorScheme.primary,
          semanticLabel: icon == Icons.directions_car
              ? 'Alquiler de autos'
              : 'Alquiler de motos',
        ),
      ),
    );
  }).toList();

  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'car',
                          label: Text('Autos'),
                          icon: Icon(Icons.directions_car),
                        ),
                        ButtonSegment(
                          value: 'motorcycle',
                          label: Text('Motos'),
                          icon: Icon(Icons.two_wheeler),
                        ),
                      ],
                      selected: {_kind},
                      onSelectionChanged: (value) =>
                          setState(() => _kind = value.first),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Usar mi ubicacion',
                    onPressed: _gettingLocation
                        ? null
                        : () => _useCurrentLocation(app),
                    icon: _gettingLocation
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Radio'),
                  const SizedBox(width: 8),
                  for (final radius in [3000, 8000, 15000])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('${radius ~/ 1000} km'),
                        selected: _radius == radius,
                        onSelected: (_) => setState(() => _radius = radius),
                      ),
                    ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: app.buscandoEmpresas ? null : () => _search(app),
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar aqui'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _initialLima,
              initialZoom: 12,
              onPositionChanged: (camera, hasGesture) =>
                  _center = camera.center,
              onTap: (tapPosition, point) => setState(() => _center = point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.alquiler_vehiculos',
                maxZoom: 19,
                tileProvider: NetworkTileProvider(
                  cachingProvider:
                      BuiltInMapCachingProvider.getOrCreateInstance(
                        maxCacheSize: 120 * 1024 * 1024,
                      ),
                ),
              ),
              MarkerLayer(markers: _markers(app)),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: _openOsmCopyright,
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          height: app.empresas.isEmpty ? 100 : 196,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: app.buscandoEmpresas
              ? const Center(child: CircularProgressIndicator())
              : app.empresas.isEmpty
              ? const _NoCompaniesPanel()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Empresas de alquiler en OpenStreetMap',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: ListView.separated(
                        itemCount: app.empresas.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final company = app.empresas[index];
                          final distance = company.distanceMeters >= 1000
                              ? '${(company.distanceMeters / 1000).toStringAsFixed(1)} km'
                              : '${company.distanceMeters.round()} m';
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              child: Icon(
                                _kind == 'car'
                                    ? Icons.directions_car
                                    : Icons.two_wheeler,
                              ),
                            ),
                            title: Text(
                              company.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${company.address}\n$distance',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Icon(
                              widget.selectOnTap
                                  ? Icons.chevron_right
                                  : Icons.open_in_new,
                            ),
                            onTap: () => _selectCompany(app, company),
                          );
                        },
                      ),
                    ),
                    const Text(
                      'Datos © OpenStreetMap contributors. La cobertura depende de los datos colaborativos registrados.',
                      style: TextStyle(fontSize: 10),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _NoCompaniesPanel extends StatelessWidget {
  const _NoCompaniesPanel();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(12),
      child: Text(
        'Mueve el mapa a tu zona o usa tu ubicacion y toca Buscar aqui. Si no aparecen empresas, puede que esa zona no tenga sucursales registradas en OpenStreetMap.',
        textAlign: TextAlign.center,
      ),
    ),
  );
}

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({super.key});
  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

class _ReservasScreenState extends State<ReservasScreen> {
  String _tab = 'active';
  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    final list = app.reservas
        .where(
          (reservation) => _tab == 'active'
              ? reservation.estado != 'cancelled' &&
                    reservation.fin.isAfter(DateTime.now())
              : reservation.estado == 'cancelled' ||
                    !reservation.fin.isAfter(DateTime.now()),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'active', label: Text('Activas')),
              ButtonSegment(value: 'history', label: Text('Historial')),
            ],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
        ),
        if (app.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              app.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Expanded(
          child: list.isEmpty
              ? const _EmptyState(
                  icon: Icons.calendar_month,
                  message: 'Aun no hay solicitudes para mostrar.',
                )
              : RefreshIndicator(
                  onRefresh: app.refreshReservations,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: list.length,
                    itemBuilder: (context, index) => _ReservationCard(
                      reservation: list[index],
                      onCancel: () => _cancel(context, app, list[index]),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _cancel(
    BuildContext context,
    AppController app,
    SolicitudReserva item,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar solicitud'),
        content: const Text(
          'Solo se pueden cancelar solicitudes pendientes que aun no hayan sido aceptadas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar solicitud'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await app.cancelReservation(item.id);
    } catch (error) {
      if (context.mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
    }
  }
}

Future<void> _openCompanyOnOsm(SolicitudReserva reservation) async {
  if (reservation.lugarId.startsWith('node/') ||
      reservation.lugarId.startsWith('way/') ||
      reservation.lugarId.startsWith('relation/')) {
    await _openOsmElement(reservation.lugarId);
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation, required this.onCancel});
  final SolicitudReserva reservation;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final pending = reservation.estado == 'request_pending';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  reservation.tipo == 'car'
                      ? Icons.directions_car
                      : Icons.two_wheeler,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reservation.vehiculoNombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    pending
                        ? 'Pendiente'
                        : reservation.estado == 'cancelled'
                        ? 'Cancelada'
                        : 'Finalizada',
                  ),
                ),
              ],
            ),
            Text(
              '${_date(reservation.inicio)} - ${_date(reservation.fin)} · ${reservation.dias} día(s)',
            ),
            Text(
              'S/ ${reservation.total.toStringAsFixed(2)} estimado · ${reservation.estado}',
            ),
            if (reservation.empresaNombre != null)
              Text(reservation.empresaNombre!),
            if (reservation.empresaDireccion != null &&
                reservation.empresaDireccion!.isNotEmpty)
              Text(reservation.empresaDireccion!),
            TextButton.icon(
              onPressed: reservation.lugarId.contains('/')
                  ? () => _openCompanyOnOsm(reservation)
                  : null,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Ver empresa en OpenStreetMap'),
            ),
            if (pending)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.close),
                  label: const Text('Cancelar solicitud'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    final list = app.vehiculosFavoritos;
    if (list.isEmpty)
      return const _EmptyState(
        icon: Icons.favorite_border,
        message: 'Guarda autos o motos con el corazon para verlos aqui.',
      );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [for (final vehicle in list) VehicleCard(vehicle: vehicle)],
    );
  }
}

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 14),
        const CircleAvatar(
          radius: 42,
          child: Icon(Icons.person_outline, size: 42),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Usuario de prueba',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const Center(
          child: Text('Datos compartidos en el servicio local de la PC'),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Stat(value: '${app.reservas.length}', label: 'Solicitudes'),
                _Stat(value: '${app.favoritos.length}', label: 'Favoritos'),
                _Stat(value: '${app.vehiculos.length}', label: 'Vehiculos'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Configuracion'),
            subtitle: const Text('Tema visual'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ConfiguracionScreen()),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Esta version de prueba no crea cuentas, no procesa pagos y no envia notificaciones. Las solicitudes se guardan en el servicio de la PC y esperan confirmacion de una empresa.',
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      Text(label),
    ],
  );
}

class ConfiguracionScreen extends StatelessWidget {
  const ConfiguracionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = _AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Configuracion')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Tema',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: app.themeMode,
            onChanged: (value) {
              if (value != null) app.changeTheme(value);
            },
            child: const Column(
              children: [
                RadioListTile<String>(
                  value: 'system',
                  title: Text('Segun el sistema'),
                ),
                RadioListTile<String>(value: 'light', title: Text('Claro')),
                RadioListTile<String>(value: 'dark', title: Text('Oscuro')),
              ],
            ),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.storage_outlined),
            title: Text('Almacenamiento'),
            subtitle: Text(
              'Favoritos, solicitudes y tema se guardan en la PC, no en el almacenamiento del telefono.',
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});
  final IconData icon;
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

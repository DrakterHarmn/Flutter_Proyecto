part of '../main.dart';

class CompanyMapScreen extends StatelessWidget {
  const CompanyMapScreen({super.key});
  @override
  Widget build(BuildContext context) => const CompanySearchMap();
}

class CompanyPickerScreen extends StatelessWidget {
  const CompanyPickerScreen({super.key, this.kind = 'car'});
  final String kind;
  @override
  Widget build(BuildContext context) => AnalyticsScreen(
    analytics: AppScope.of(context).analytics,
    screen: AppScreen.pickup,
    child: Scaffold(
      appBar: AppBar(title: const Text('Empresa de recojo')),
      body: CompanySearchMap(selectOnTap: true, initialKind: kind),
    ),
  );
}

class CompanySearchMap extends StatefulWidget {
  const CompanySearchMap({
    super.key,
    this.selectOnTap = false,
    this.initialKind,
  });
  final String? initialKind;
  final bool selectOnTap;
  @override
  State<CompanySearchMap> createState() => _CompanySearchMapState();
}

class _CompanySearchMapState extends State<CompanySearchMap> {
  static const _mapsChannel = MethodChannel('renta/maps_config');
  GoogleMapController? _map;
  final _webMap = fm.MapController();
  bool _webMapReady = false;
  LatLng _center = _initialLima;
  String _kind = 'car';
  int _radius = 3000;
  bool _gettingLocation = false;
  bool _mapsConfigured = false;
  bool _hasSearched = false;
  bool _restoredSearch = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restoredSearch) return;
    _restoredSearch = true;
    final app = AppScope.of(context);
    if (app.latitude != null && app.longitude != null) {
      _center = LatLng(app.latitude!, app.longitude!);
      _kind = widget.initialKind ?? app.tipoBusqueda;
      _radius = app.radioBusqueda;
      _hasSearched = true;
    }
  }

  @override
  void dispose() {
    _map?.dispose();
    _webMap.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind ?? 'car';
    _loadMapsConfiguration();
  }

  Future<void> _loadMapsConfiguration() async {
    if (kIsWeb) return;
    try {
      final configured =
          await _mapsChannel.invokeMethod<bool>('isConfigured') ?? false;
      if (mounted) setState(() => _mapsConfigured = configured);
    } on PlatformException {
      if (mounted) setState(() => _mapsConfigured = false);
    } on MissingPluginException {
      if (mounted) setState(() => _mapsConfigured = false);
    }
  }

  Future<LatLng?> _editSearchLocation() async {
    final latController = TextEditingController(
      text: _center.latitude.toStringAsFixed(5),
    );
    final lngController = TextEditingController(
      text: _center.longitude.toStringAsFixed(5),
    );
    final point = await showDialog<LatLng>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Elegir punto de búsqueda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Escribe las coordenadas o elige tu ubicación GPS.'),
            const SizedBox(height: 12),
            TextField(
              controller: latController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(labelText: 'Latitud'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: lngController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(labelText: 'Longitud'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final lat = double.tryParse(
                latController.text.trim().replaceAll(',', '.'),
              );
              final lng = double.tryParse(
                lngController.text.trim().replaceAll(',', '.'),
              );
              if (lat == null ||
                  lng == null ||
                  lat < -90 ||
                  lat > 90 ||
                  lng < -180 ||
                  lng > 180) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Ingresa una latitud y longitud válidas.'),
                  ),
                );
                return;
              }
              Navigator.pop(dialogContext, LatLng(lat, lng));
            },
            child: const Text('Usar ubicación'),
          ),
        ],
      ),
    );
    latController.dispose();
    lngController.dispose();
    return point;
  }

  Future<void> _setSearchLocation(AppController app) async {
    final point = await _editSearchLocation();
    if (point == null || !mounted) return;
    setState(() => _center = point);
    await _map?.animateCamera(CameraUpdate.newLatLngZoom(point, 14));
    if (kIsWeb && _webMapReady) {
      _webMap.move(ll.LatLng(point.latitude, point.longitude), 14);
    }
    if (mounted) await _search(app);
  }

  Future<void> _useCurrentLocation(AppController app) async {
    setState(() => _gettingLocation = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception(
          'Activa la ubicación del dispositivo para buscar cerca de ti.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception(
          'Se necesita permiso de ubicación mientras usas la app.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _center = LatLng(position.latitude, position.longitude);
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(_center, 14));
      if (kIsWeb && _webMapReady) {
        _webMap.move(ll.LatLng(_center.latitude, _center.longitude), 14);
      }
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
    if (app.buscandoEmpresas) return;
    setState(() => _hasSearched = true);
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
      return;
    }
    final point = LatLng(company.latitude, company.longitude);
    _center = point;
    _map?.animateCamera(CameraUpdate.newLatLngZoom(point, 15));
    if (kIsWeb && _webMapReady) {
      _webMap.move(ll.LatLng(point.latitude, point.longitude), 15);
    }
  }

  Set<Marker> _markers(AppController app) =>
      (app.tipoBusqueda != _kind ? <RentalCompany>[] : app.empresas).map((
        company,
      ) {
        return Marker(
          markerId: MarkerId(company.id),
          position: LatLng(company.latitude, company.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueViolet,
          ),
          infoWindow: InfoWindow(
            title: company.name,
            snippet: company.address,
            onTap: () => _selectCompany(app, company),
          ),
          onTap: () => _selectCompany(app, company),
          consumeTapEvents: true,
        );
      }).toSet();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final companies = app.tipoBusqueda == _kind
        ? app.empresas
        : <RentalCompany>[];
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
                      onSelectionChanged:
                          app.buscandoEmpresas || widget.selectOnTap
                          ? null
                          : (value) async {
                              setState(() => _kind = value.first);
                              if (_hasSearched) await _search(app);
                            },
                    ),
                  ),
                  IconButton(
                    tooltip: 'Usar mi ubicación',
                    onPressed: _gettingLocation || app.buscandoEmpresas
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
                  const Icon(Icons.location_searching, size: 17),
                  const SizedBox(width: 5),
                  const Expanded(
                    child: Text(
                      'Mueve el mapa, usa GPS o escribe coordenadas',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: app.buscandoEmpresas
                        ? null
                        : () => _setSearchLocation(app),
                    icon: const Icon(
                      Icons.edit_location_alt_outlined,
                      size: 17,
                    ),
                    label: const Text('Ubicación'),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Radio'),
                  const SizedBox(width: 8),
                  for (final radius in [3000, 8000, 15000])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('${radius ~/ 1000} km'),
                        selected: _radius == radius,
                        onSelected: app.buscandoEmpresas
                            ? null
                            : (_) async {
                                setState(() => _radius = radius);
                                if (_hasSearched) await _search(app);
                              },
                      ),
                    ),
                  FilledButton.tonalIcon(
                    onPressed: app.buscandoEmpresas ? null : () => _search(app),
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar aquí'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: kIsWeb
              ? fm.FlutterMap(
                  mapController: _webMap,
                  options: fm.MapOptions(
                    initialCenter: ll.LatLng(
                      _center.latitude,
                      _center.longitude,
                    ),
                    initialZoom: 12,
                    onMapReady: () => _webMapReady = true,
                    onPositionChanged: (camera, gesture) {
                      _center = LatLng(
                        camera.center.latitude,
                        camera.center.longitude,
                      );
                    },
                    onTap: (position, point) =>
                        _center = LatLng(point.latitude, point.longitude),
                  ),
                  children: [
                    fm.TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.alquiler_vehiculos',
                    ),
                    fm.MarkerLayer(
                      markers: [
                        for (final company in companies)
                          fm.Marker(
                            point: ll.LatLng(
                              company.latitude,
                              company.longitude,
                            ),
                            width: 48,
                            height: 48,
                            child: IconButton(
                              tooltip: company.name,
                              onPressed: () => _selectCompany(app, company),
                              icon: Icon(
                                Icons.location_on,
                                color: Theme.of(context).colorScheme.primary,
                                size: 36,
                              ),
                            ),
                          ),
                      ],
                    ),
                    fm.RichAttributionWidget(
                      attributions: [
                        fm.TextSourceAttribution(
                          'OpenStreetMap contributors',
                          onTap: () => launchUrl(
                            Uri.parse(
                              'https://www.openstreetmap.org/copyright',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : _mapsConfigured
              ? GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _center,
                    zoom: 12,
                  ),
                  onMapCreated: (controller) => _map = controller,
                  onCameraMove: (position) => _center = position.target,
                  onTap: (point) => _center = point,
                  markers: _markers(app),
                  myLocationButtonEnabled: false,
                  myLocationEnabled: false,
                  mapToolbarEnabled: false,
                  zoomControlsEnabled: false,
                  compassEnabled: true,
                  buildingsEnabled: true,
                  mapType: MapType.normal,
                )
              : _MapsConfigurationNotice(onRetry: _loadMapsConfiguration),
        ),
        Container(
          height: companies.isEmpty ? 128 : 196,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: app.buscandoEmpresas && companies.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 10),
                      Text('Buscando empresas cercanas…'),
                      Text(
                        'Si el servicio no responde, podrás volver a intentarlo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                )
              : companies.isEmpty
              ? _NoCompaniesPanel(
                  message:
                      app.avisoBusqueda ??
                      (_hasSearched
                          ? 'No hay empresas registradas en OpenStreetMap para esta zona y tipo de vehículo. Amplía el radio o cambia de ubicación.'
                          : 'Usa tu ubicación GPS o mueve el mapa y toca Buscar aquí para encontrar locales.'),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (app.buscandoEmpresas) const LinearProgressIndicator(),
                    Text(
                      '${companies.length} locales encontrados',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (app.avisoBusqueda != null)
                      Text(
                        app.avisoBusqueda!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: ListView.separated(
                        itemCount: companies.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final company = companies[index];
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
                              company.address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  distance,
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  widget.selectOnTap
                                      ? Icons.chevron_right
                                      : Icons.near_me_outlined,
                                  size: 17,
                                ),
                              ],
                            ),
                            onTap: () => _selectCompany(app, company),
                          );
                        },
                      ),
                    ),
                    const Text(
                      'Empresas: © OpenStreetMap contributors. La cobertura depende de los datos registrados en cada zona.',
                      style: TextStyle(fontSize: 10),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _MapsConfigurationNotice extends StatelessWidget {
  const _MapsConfigurationNotice({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.map_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          const Text(
            'Falta configurar Google Maps para Android.',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Agrega MAPS_API_KEY=tu_clave a android/local.properties, habilita Maps SDK for Android en Google Cloud y vuelve a ejecutar la app.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Volver a comprobar'),
          ),
        ],
      ),
    ),
  );
}

class _NoCompaniesPanel extends StatelessWidget {
  const _NoCompaniesPanel({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}

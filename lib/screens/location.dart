part of '../main.dart';

class CompanyMapScreen extends StatelessWidget {
  const CompanyMapScreen({super.key});
  @override
  Widget build(BuildContext context) => const CompanySearchMap();
}

class CompanyPickerScreen extends StatelessWidget {
  const CompanyPickerScreen({
    super.key,
    this.kind = 'car',
    this.requiredBranchId,
  });
  final String kind;
  final String? requiredBranchId;
  @override
  Widget build(BuildContext context) => AnalyticsScreen(
    analytics: AppScope.of(context).analytics,
    screen: AppScreen.pickup,
    child: Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Empresa de recojo'))),
      body: CompanySearchMap(
        selectOnTap: true,
        initialKind: kind,
        requiredBranchId: requiredBranchId,
      ),
    ),
  );
}

class CompanySearchMap extends StatefulWidget {
  const CompanySearchMap({
    super.key,
    this.selectOnTap = false,
    this.initialKind,
    this.requiredBranchId,
  });
  final String? initialKind;
  final String? requiredBranchId;
  final bool selectOnTap;
  @override
  State<CompanySearchMap> createState() => _CompanySearchMapState();
}

class _CompanySearchMapState extends State<CompanySearchMap> {
  final _map = fm.MapController();
  bool _ready = false,
      _restored = false,
      _gettingLocation = false,
      _external = false;
  LatLng _center = _initialLima;
  late String _kind = widget.initialKind ?? 'car';
  int _radius = 3000;
  // El catálogo propio (empresas + flota) es la fuente principal en Android y web.
  late bool _allCatalog = widget.requiredBranchId == null;

  /// Local mostrado en la tarjeta inferior (pestaña Mapa).
  RentalCompany? _selected;
  final _query = TextEditingController();

  String _label(AppController app, RentalCompany company) =>
      app.companyCatalog
          .where((c) => c.id == company.id)
          .firstOrNull
          ?.displayName ??
      company.name;

  void _fitCatalog(AppController app) {
    if (!_ready || !_allCatalog || _external) return;
    final points = app.companyCatalog
        .where((c) => c.kinds.contains(_kind))
        .map((c) => ll.LatLng(c.latitude, c.longitude))
        .toList();
    if (points.isEmpty) return;
    _map.fitCamera(
      fm.CameraFit.bounds(
        bounds: fm.LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(60),
        maxZoom: 14,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restored) return;
    _restored = true;
    final app = AppScope.of(context);
    if (app.latitude != null && app.longitude != null) {
      _center = LatLng(app.latitude!, app.longitude!);
      _radius = app.radioBusqueda;
      _kind = widget.initialKind ?? app.tipoBusqueda;
    }
    final bound = app.companyCatalog
        .where((c) => c.id == widget.requiredBranchId)
        .firstOrNull;
    if (bound != null) _center = LatLng(bound.latitude, bound.longitude);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _search(app);
    });
  }

  @override
  void dispose() {
    _query.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _search(AppController app) async {
    if (app.buscandoEmpresas) return;
    if (_external) {
      await app.searchCompanies(
        lat: _center.latitude,
        lng: _center.longitude,
        kind: _kind,
        radius: _radius,
      );
    } else {
      await app.searchCompanyCatalog(
        lat: _center.latitude,
        lng: _center.longitude,
        kind: _kind,
        radius: _radius,
      );
    }
  }

  Future<void> _moveTo(LatLng point, AppController app) async {
    setState(() => _center = point);
    if (_ready) _map.move(ll.LatLng(point.latitude, point.longitude), 14);
    await _search(app);
  }

  Future<void> _editLocation(AppController app) async {
    final lat = TextEditingController(
      text: _center.latitude.toStringAsFixed(6),
    );
    final lng = TextEditingController(
      text: _center.longitude.toStringAsFixed(6),
    );
    final form = GlobalKey<FormState>();
    String? validate(String? value, double limit) {
      final n = double.tryParse((value ?? '').replaceAll(',', '.'));
      return n == null || !n.isFinite || n.abs() > limit
          ? 'Coordenada inválida.'
          : null;
    }

    final point = await showDialog<LatLng>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Elegir punto de búsqueda')),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: lat,
                decoration: InputDecoration(labelText: tr(context, 'Latitud')),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                validator: (v) => trNullable(context, validate(v, 90)),
              ),
              TextFormField(
                controller: lng,
                decoration: InputDecoration(labelText: tr(context, 'Longitud')),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                validator: (v) => trNullable(context, validate(v, 180)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr(context, 'Cancelar')),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(
                  context,
                  LatLng(
                    double.parse(lat.text.replaceAll(',', '.')),
                    double.parse(lng.text.replaceAll(',', '.')),
                  ),
                );
              }
            },
            child: Text(tr(context, 'Usar ubicación')),
          ),
        ],
      ),
    );
    lat.dispose();
    lng.dispose();
    if (point != null && mounted) await _moveTo(point, app);
  }

  Future<void> _gps(AppController app) async {
    setState(() => _gettingLocation = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Activa la ubicación del dispositivo.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError(
          'Permite el acceso a tu ubicación o escribe las coordenadas.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (mounted) {
        await _moveTo(LatLng(position.latitude, position.longitude), app);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                context,
                'No se pudo obtener tu ubicación. Puedes mover el mapa o escribir coordenadas.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  Future<void> _register(AppController app) async {
    final company = await Navigator.push<CatalogCompany>(
      context,
      MaterialPageRoute(
        builder: (_) => CatalogCompanyEditor(
          controller: app,
          latitude: _center.latitude,
          longitude: _center.longitude,
          initialKind: _kind,
        ),
      ),
    );
    if (company == null || !mounted) return;
    setState(() => _external = false);
    await _moveTo(LatLng(company.latitude, company.longitude), app);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'Empresa guardada en tu catálogo.')),
        ),
      );
    }
  }

  Future<void> _catalog(AppController app) async {
    final selected = await Navigator.push<RentalCompany>(
      context,
      MaterialPageRoute(
        builder: (_) => CompanyCatalogScreen(
          controller: app,
          latitude: _center.latitude,
          longitude: _center.longitude,
          selectKind: widget.selectOnTap ? _kind : null,
          requiredBranchId: widget.requiredBranchId,
        ),
      ),
    );
    if (!mounted) return;
    if (selected != null) {
      await _selectCompany(app, selected);
      return;
    }
    setState(() => _external = false);
    await _search(app);
  }

  Future<void> _selectCompany(AppController app, RentalCompany company) async {
    if (widget.requiredBranchId != null &&
        company.id != widget.requiredBranchId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'Este vehículo corresponde a otra sede.')),
        ),
      );
      return;
    }
    if (widget.selectOnTap && company.primaryType.startsWith('published_')) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr(context, 'Confirma el recojo con la empresa')),
          content: Text(
            tr(
              context,
              '${company.name} publica este local. La app no tiene convenio ni consulta stock. Confirma dirección de entrega, precio y disponibilidad antes de continuar.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr(context, 'Volver')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr(context, 'He confirmado con la empresa')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    if (widget.selectOnTap && company.isSalesOnly) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr(context, 'Confirma el servicio de alquiler')),
          content: Text(
            tr(
              context,
              '${company.name} figura como local de venta. Continúa solo si la empresa te confirmó que ofrece alquiler y recojo en este local.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr(context, 'Volver')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr(context, 'Confirmé el alquiler con la empresa')),
            ),
          ],
        ),
      );
      if (accepted != true || !mounted) return;
    }
    app.selectCompany(company);
    if (widget.selectOnTap) {
      Navigator.pop(context, company);
      return;
    }
    if (_ready) _map.move(ll.LatLng(company.latitude, company.longitude), 15);
    setState(() => _center = LatLng(company.latitude, company.longitude));
    await _showFleet(app, company);
  }

  /// Hoja con los datos del local y los vehículos que publica en la app.
  Future<void> _showFleet(AppController app, RentalCompany company) async {
    final entry = app.companyCatalog
        .where((c) => c.id == company.id)
        .firstOrNull;
    final fleet = app.vehiculos
        .where(
          (v) =>
              v.branchId == company.id ||
              (entry?.companyId != null &&
                  v.companyId == entry!.companyId &&
                  v.branchId == null),
        )
        .toList();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => CompanyFleetSheet(
        title: _label(app, company),
        address: company.address,
        category: company.categoryLabel,
        phone: entry?.phone ?? '',
        fromOsm:
            company.id.startsWith('node/') ||
            company.id.startsWith('way/') ||
            company.id.startsWith('relation/'),
        fleet: fleet,
        onOpenVehicle: (vehicle) {
          Navigator.pop(sheet);
          Navigator.push(
            context,
            premiumPageRoute(DetalleScreen(vehicle: vehicle)),
          );
        },
      ),
    );
  }

  /// Vehículos que la app publica para este local.
  List<Vehiculo> _fleetOf(AppController app, RentalCompany company) {
    final entry = app.companyCatalog
        .where((c) => c.id == company.id)
        .firstOrNull;
    return app.vehiculos
        .where(
          (v) =>
              v.branchId == company.id ||
              (entry?.companyId != null &&
                  v.companyId == entry!.companyId &&
                  v.branchId == null),
        )
        .toList();
  }

  bool _isOsm(RentalCompany company) =>
      company.id.startsWith('node/') ||
      company.id.startsWith('way/') ||
      company.id.startsWith('relation/');

  String _distance(RentalCompany company) => company.distanceMeters >= 1000
      ? '${(company.distanceMeters / 1000).toStringAsFixed(1)} km'
      : '${company.distanceMeters.round()} m';

  /// Toque en un local: al reservar lo elige; en la pestaña Mapa lo muestra
  /// en la tarjeta inferior y centra el mapa.
  Future<void> _tapCompany(AppController app, RentalCompany company) async {
    if (widget.selectOnTap) {
      await _selectCompany(app, company);
      return;
    }
    app.selectCompany(company);
    if (_ready) _map.move(ll.LatLng(company.latitude, company.longitude), 15);
    setState(() {
      _selected = company;
      _center = LatLng(company.latitude, company.longitude);
    });
  }

  Future<void> _setRadius(AppController app, int? radius) async {
    setState(() {
      _selected = null;
      if (radius == null) {
        _allCatalog = true;
      } else {
        _radius = radius;
        _allCatalog = false;
      }
    });
    if (radius == null) {
      _fitCatalog(app);
    } else {
      await _search(app);
    }
  }

  Widget _floatingBox({required Widget child}) => Material(
    color: Theme.of(context).colorScheme.surface,
    elevation: 2,
    shadowColor: Colors.black38,
    borderRadius: BorderRadius.circular(16),
    child: child,
  );

  Widget _chip({
    required String label,
    required bool selected,
    VoidCallback? onTap,
    IconData? icon,
    Key? key,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? (dark ? AppTheme.darkText : AppTheme.ink)
        : scheme.surface;
    final fg = selected
        ? (dark ? AppTheme.ink : Colors.white)
        : scheme.onSurface;
    return Material(
      key: key,
      color: bg,
      elevation: selected ? 0 : 1,
      shadowColor: Colors.black38,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: onTap == null && !selected
                      ? scheme.onSurfaceVariant
                      : fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 4),
                Icon(icon, size: 16, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _topControls(AppController app) {
    final busy = app.buscandoEmpresas;
    final canChangeKind = !widget.selectOnTap && !busy;
    Future<void> setKind(String kind) async {
      setState(() {
        _kind = kind;
        _selected = null;
      });
      await _search(app);
      _fitCatalog(app);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _floatingBox(
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(Icons.search_rounded, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() => _selected = null),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: tr(context, 'Buscar empresa o dirección'),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (_query.text.isNotEmpty)
                IconButton(
                  tooltip: tr(context, 'Limpiar búsqueda'),
                  onPressed: () => setState(_query.clear),
                  icon: const Icon(Icons.close_rounded),
                ),
              IconButton(
                tooltip: tr(context, 'Usar mi ubicación'),
                onPressed: _gettingLocation || busy ? null : () => _gps(app),
                icon: Icon(
                  _gettingLocation ? Icons.hourglass_top : Icons.my_location,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: tr(context, 'Más opciones'),
                onSelected: (value) => switch (value) {
                  'location' => _editLocation(app),
                  'catalog' => _catalog(app),
                  _ => null,
                },
                itemBuilder: (menu) => [
                  PopupMenuItem(
                    value: 'location',
                    child: ListTile(
                      leading: const Icon(Icons.edit_location_alt_outlined),
                      title: Text(tr(menu, 'Ubicación manual')),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'catalog',
                    child: ListTile(
                      leading: const Icon(Icons.list_alt),
                      title: Text(tr(menu, 'Mi catálogo')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              _chip(
                label: tr(context, 'Autos'),
                selected: _kind == 'car',
                onTap: canChangeKind && _kind != 'car'
                    ? () => setKind('car')
                    : null,
              ),
              const SizedBox(width: 8),
              _chip(
                label: tr(context, 'Motos'),
                selected: _kind == 'motorcycle',
                onTap: canChangeKind && _kind != 'motorcycle'
                    ? () => setKind('motorcycle')
                    : null,
              ),
              const SizedBox(width: 8),
              PopupMenuButton<int>(
                tooltip: tr(context, 'Zona de búsqueda'),
                enabled: !busy,
                onSelected: (value) =>
                    _setRadius(app, value == 0 ? null : value),
                itemBuilder: (menu) => [
                  if (!_external && widget.requiredBranchId == null)
                    CheckedPopupMenuItem(
                      value: 0,
                      checked: _allCatalog,
                      child: Text(tr(menu, 'Todo el catálogo')),
                    ),
                  for (final radius in [3000, 8000, 15000])
                    CheckedPopupMenuItem(
                      value: radius,
                      checked: !_allCatalog && _radius == radius,
                      child: Text(tr(menu, 'Radio ${radius ~/ 1000} km')),
                    ),
                ],
                child: IgnorePointer(
                  child: _chip(
                    label: tr(
                      context,
                      _allCatalog && !_external
                          ? 'Todo el catálogo'
                          : 'Radio ${_radius ~/ 1000} km',
                    ),
                    selected: false,
                    onTap: () {},
                    icon: Icons.expand_more_rounded,
                  ),
                ),
              ),
              if (widget.requiredBranchId == null) ...[
                const SizedBox(width: 8),
                _chip(
                  label: tr(
                    context,
                    _external ? 'Usar catálogo' : 'Explorar OSM',
                  ),
                  selected: _external,
                  onTap: busy
                      ? null
                      : () async {
                          setState(() {
                            _external = !_external;
                            _selected = null;
                          });
                          await _search(app);
                        },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              elevation: 3,
            ),
            onPressed: busy
                ? null
                : () {
                    setState(() {
                      _allCatalog = false;
                      _selected = null;
                    });
                    _search(app);
                  },
            icon: const Icon(Icons.search, size: 18),
            label: Text(tr(context, 'Buscar aquí')),
          ),
        ),
      ],
    );
  }

  Widget _companyCard(AppController app, RentalCompany company) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fleet = _fleetOf(app, company);
    final entry = app.companyCatalog
        .where((c) => c.id == company.id)
        .firstOrNull;
    final phone = entry?.phone.trim() ?? '';
    final cheapest = fleet.isEmpty
        ? null
        : fleet.reduce((a, b) => a.precioDiario <= b.precioDiario ? a : b);
    final verified = company.primaryType.startsWith('published_');
    final (badge, badgeBg, badgeFg) = verified
        ? ('Verificada', AppTheme.okBg, AppTheme.okFg)
        : _isOsm(company)
        ? ('OpenStreetMap', AppTheme.mutedBg, AppTheme.mutedFg)
        : ('Tu catálogo', AppTheme.pendingBg, AppTheme.pendingFg);
    final info = [
      // Centrado en el local la distancia es ~0: no aporta.
      if (company.distanceMeters >= 50) _distance(company),
      if (fleet.isNotEmpty)
        '${fleet.length} ${_kind == 'car' ? 'autos' : 'motos'}',
      if (cheapest != null)
        'desde ${cheapest.currencySymbol} ${cheapest.precioDiario.toStringAsFixed(0)}/día',
      if (fleet.isEmpty) company.categoryLabel,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(context, _label(app, company)),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr(context, company.address),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(context, info),
                    style: text.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                tr(context, badge),
                style: text.labelSmall?.copyWith(
                  color: badgeFg,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              tooltip: tr(context, 'Ver todos los locales'),
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() => _selected = null),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            if (phone.isNotEmpty) ...[
              IconButton.outlined(
                tooltip: tr(context, 'Llamar a la empresa'),
                onPressed: () => launchUrl(
                  Uri(scheme: 'tel', path: phone.replaceAll(' ', '')),
                ),
                icon: const Icon(Icons.call_outlined),
              ),
              const SizedBox(width: 8),
            ],
            IconButton.outlined(
              tooltip: tr(context, 'Cómo llegar'),
              onPressed: () => launchUrl(
                Uri.https('www.google.com', '/maps/dir/', {
                  'api': '1',
                  'destination': '${company.latitude},${company.longitude}',
                }),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.near_me_outlined),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: widget.selectOnTap
                    ? () => _selectCompany(app, company)
                    : () => _showFleet(app, company),
                child: Text(
                  tr(
                    context,
                    widget.selectOnTap
                        ? 'Elegir esta empresa'
                        : fleet.isEmpty
                        ? 'Ver detalles'
                        : _kind == 'car'
                        ? 'Ver sus autos'
                        : 'Ver sus motos',
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _companyList(AppController app, List<RentalCompany> companies) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (app.buscandoEmpresas)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: LinearProgressIndicator(),
          ),
        Text(
          tr(
            context,
            _external
                ? '${companies.length} ${companies.length == 1 ? 'local' : 'locales'} en OpenStreetMap · sin flota publicada'
                : '${companies.length} ${companies.length == 1 ? 'local' : 'locales'} del catálogo · toca uno para ver su flota',
          ),
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (app.avisoBusqueda != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              tr(context, app.avisoBusqueda!),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        const SizedBox(height: 6),
        Flexible(
          child: companies.isEmpty
              ? SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      tr(
                        context,
                        app.buscandoEmpresas
                            ? 'Buscando empresas cercanas…'
                            : _query.text.trim().isNotEmpty
                            ? 'Ningún local coincide con tu búsqueda.'
                            : _external
                            ? 'OpenStreetMap no devolvió locales: su servicio público suele saturarse o no tiene empresas registradas en esta zona. Tu catálogo sigue disponible con su flota.'
                            : app.companyCatalog.isEmpty
                            ? 'Tu catálogo está vacío. Pulsa Registrar empresa para guardar un local real.'
                            : 'No hay empresas de este tipo dentro del radio. Amplía la zona o abre Mi catálogo.',
                      ),
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: companies.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: scheme.outlineVariant),
                  itemBuilder: (context, i) {
                    final company = companies[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _external
                              ? scheme.surfaceContainer
                              : AppTheme.amber,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _kind == 'car'
                              ? Icons.directions_car_rounded
                              : Icons.two_wheeler_rounded,
                          size: 20,
                          color: _external ? scheme.onSurface : AppTheme.ink,
                        ),
                      ),
                      title: Text(
                        tr(context, _label(app, company)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        tr(
                          context,
                          '${company.categoryLabel}\n${company.address}',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(tr(context, _distance(company))),
                      onTap: () => _tapCompany(app, company),
                    );
                  },
                ),
        ),
        if (widget.requiredBranchId == null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: app.buscandoEmpresas ? null : () => _register(app),
              icon: const Icon(Icons.add_business_outlined, size: 18),
              label: Text(tr(context, 'Registrar empresa')),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final all = !_external && _allCatalog
        ? app.companyCatalog
              .where(
                (c) =>
                    c.kinds.contains(_kind) &&
                    (widget.requiredBranchId == null ||
                        c.id == widget.requiredBranchId),
              )
              .map(
                (c) => c.asPickup(
                  _kind,
                  fromLatitude: _center.latitude,
                  fromLongitude: _center.longitude,
                ),
              )
              .toList()
        : app.tipoBusqueda == _kind
        ? app.empresas
              .where(
                (c) =>
                    widget.requiredBranchId == null ||
                    c.id == widget.requiredBranchId,
              )
              .toList()
        : <RentalCompany>[];
    final query = _query.text.trim().toLowerCase();
    final companies = query.isEmpty
        ? all
        : all
              .where(
                (c) => '${_label(app, c)} ${c.address}'.toLowerCase().contains(
                  query,
                ),
              )
              .toList();
    final selected = companies.where((c) => c.id == _selected?.id).firstOrNull;
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Positioned.fill(
            child: fm.FlutterMap(
              mapController: _map,
              options: fm.MapOptions(
                initialCenter: ll.LatLng(_center.latitude, _center.longitude),
                initialZoom: 12,
                onMapReady: () {
                  _ready = true;
                  _fitCatalog(app);
                },
                onPositionChanged: (camera, _) => _center = LatLng(
                  camera.center.latitude,
                  camera.center.longitude,
                ),
                onTap: (_, point) => setState(() {
                  _center = LatLng(point.latitude, point.longitude);
                  _selected = null;
                }),
              ),
              children: [
                fm.TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.alquiler_vehiculos',
                ),
                fm.MarkerLayer(
                  markers: [
                    for (final company in companies)
                      fm.Marker(
                        point: ll.LatLng(company.latitude, company.longitude),
                        alignment: Alignment.topCenter,
                        width: 190,
                        height: 52,
                        child: Semantics(
                          button: true,
                          label: _label(app, company),
                          child: GestureDetector(
                            onTap: () => _tapCompany(app, company),
                            child: _MapPin(
                              label: tr(context, _label(app, company)),
                              icon: _kind == 'car'
                                  ? Icons.directions_car_rounded
                                  : Icons.two_wheeler_rounded,
                              external: _external,
                              selected: company.id == selected?.id,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const Center(
                  child: IgnorePointer(child: Icon(Icons.add, size: 22)),
                ),
              ],
            ),
          ),
          Positioned(top: 12, left: 12, right: 12, child: _topControls(app)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Material(
              color: scheme.surface,
              elevation: 6,
              shadowColor: const Color(0x590E2236),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Container(
                constraints: BoxConstraints(maxHeight: box.maxHeight * .46),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Flexible(
                      child: selected == null
                          ? _companyList(app, companies)
                          : SingleChildScrollView(
                              child: _companyCard(app, selected),
                            ),
                    ),
                    InkWell(
                      onTap: () => launchUrl(
                        Uri.parse('https://www.openstreetmap.org/copyright'),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          tr(context, 'Mapa © colaboradores de OpenStreetMap'),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Marcador en forma de pastilla: ámbar para el catálogo (con flota),
/// marino para OpenStreetMap. El seleccionado se agranda.
class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.label,
    required this.icon,
    required this.external,
    required this.selected,
  });
  final String label;
  final IconData icon;
  final bool external, selected;

  @override
  Widget build(BuildContext context) {
    final bg = external ? AppTheme.ink : AppTheme.amber;
    final fg = external ? Colors.white : AppTheme.ink;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedScale(
          scale: selected ? 1.12 : 1,
          duration: const Duration(milliseconds: 180),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 186),
            padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppTheme.ink : Colors.white,
                width: selected ? 3 : 2.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4D0E2236),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(width: 3, height: 10, color: AppTheme.ink),
      ],
    );
  }
}

/// Datos del local y su flota publicada. OpenStreetMap nunca trae flota.
class CompanyFleetSheet extends StatelessWidget {
  const CompanyFleetSheet({
    super.key,
    required this.title,
    required this.address,
    required this.category,
    required this.phone,
    required this.fromOsm,
    required this.fleet,
    required this.onOpenVehicle,
  });
  final String title, address, category, phone;
  final bool fromOsm;
  final List<Vehiculo> fleet;
  final ValueChanged<Vehiculo> onOpenVehicle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final cheapest = fleet.isEmpty
        ? null
        : fleet.reduce((a, b) => a.precioDiario <= b.precioDiario ? a : b);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: fleet.isEmpty ? .42 : .62,
      minChildSize: .3,
      maxChildSize: .92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            tr(context, title),
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            tr(context, address),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              context,
              cheapest == null
                  ? category
                  : '${fleet.length} vehículo(s) · desde ${cheapest.currencySymbol} ${cheapest.precioDiario.toStringAsFixed(0)}/día',
            ),
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (phone.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => launchUrl(
                Uri(scheme: 'tel', path: phone.replaceAll(' ', '')),
              ),
              icon: const Icon(Icons.call_outlined),
              label: Text(tr(context, 'Llamar a la empresa')),
            ),
          ],
          const SizedBox(height: 16),
          if (fleet.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTheme.radiusButton),
              ),
              child: Text(
                tr(
                  context,
                  fromOsm
                      ? 'OpenStreetMap solo indica dónde está el local; no publica qué vehículos tiene. Llama a la empresa o regístrala en tu catálogo.'
                      : 'Esta empresa aún no tiene flota publicada en la app. Consulta su disponibilidad por teléfono.',
                ),
              ),
            )
          else ...[
            Text(
              tr(context, 'Flota publicada'),
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final vehicle in fleet)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onOpenVehicle(vehicle),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 84,
                            height: 60,
                            child: vehicle.imagen.isEmpty
                                ? ColoredBox(color: scheme.surfaceContainer)
                                : Image.asset(
                                    vehicle.imagen,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => ColoredBox(
                                      color: scheme.surfaceContainer,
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
                                tr(context, vehicle.nombre),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                tr(
                                  context,
                                  '${vehicle.categoria} · ${vehicle.transmision}',
                                ),
                                style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${vehicle.currencySymbol} ${vehicle.precioDiario.toStringAsFixed(0)}',
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

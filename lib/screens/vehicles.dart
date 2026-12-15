part of '../main.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key, this.onOpenMap});

  /// Abre la pestaña Mapa (la provee la pantalla principal).
  final VoidCallback? onOpenMap;
  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  static const _all = 'Todos', _favorites = 'Favoritos';
  String _kind = 'car';
  String _category = _all;

  /// Empresa elegida en "Lugar de recojo"; null = todas.
  String? _company;
  final _search = TextEditingController();
  DateTimeRange? _dates;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final chosen = await showDateRangePicker(
      context: context,
      firstDate: now,
      saveText: tr(context, 'Guardar fechas'),
      helpText: tr(context, 'Selecciona salida y entrega'),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _dates != null && !_dates!.start.isBefore(now)
          ? _dates
          : null,
    );
    if (chosen == null || !mounted) return;
    if (chosen.duration.inDays < 1 || chosen.duration.inDays > 90) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'El alquiler debe durar de 1 a 90 días.')),
        ),
      );
      return;
    }
    setState(() => _dates = chosen);
  }

  /// Hoja para elegir la empresa de recojo y filtrar la lista por ella.
  Future<void> _pickCompany(List<Vehiculo> ofKind) async {
    final app = AppScope.of(context);
    final byCompany = <String, List<Vehiculo>>{};
    for (final v in ofKind) {
      if (v.companyName != null) {
        (byCompany[v.companyName!] ??= []).add(v);
      }
    }
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) {
        final text = Theme.of(sheet).textTheme;
        final scheme = Theme.of(sheet).colorScheme;
        Widget option({
          required String? value,
          required String title,
          required String subtitle,
          required IconData icon,
        }) {
          final selected = _company == value;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusButton),
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: ListTile(
              selected: selected,
              leading: Icon(icon),
              title: Text(
                tr(sheet, title),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(tr(sheet, subtitle)),
              trailing: selected
                  ? Icon(Icons.check_circle, color: scheme.primary)
                  : null,
              // '' significa "todas"; null es cerrar sin elegir.
              onTap: () => Navigator.pop(sheet, value ?? ''),
            ),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr(sheet, 'Lugar de recojo'),
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    sheet,
                    'Elige una empresa para ver solo sus vehículos. La sede exacta se confirma al reservar.',
                  ),
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      if (byCompany.length > 1)
                        option(
                          value: null,
                          title: 'Todas las empresas',
                          subtitle: '${ofKind.length} vehículo(s)',
                          icon: Icons.apps_rounded,
                        ),
                      for (final entry in byCompany.entries)
                        option(
                          value: entry.key,
                          title: entry.key,
                          subtitle:
                              '${(entry.value.first.branchName ?? '').split(' · recojo').first} · ${entry.value.length} vehículo(s)\n${app.companyCatalog.where((c) => c.id == entry.value.first.branchId).firstOrNull?.address ?? ''}'
                                  .trim(),
                          icon: _kind == 'car'
                              ? Icons.directions_car_outlined
                              : Icons.two_wheeler_outlined,
                        ),
                    ],
                  ),
                ),
                if (widget.onOpenMap != null) ...[
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheet);
                      widget.onOpenMap!();
                    },
                    icon: const Icon(Icons.map_outlined),
                    label: Text(tr(sheet, 'Ver sedes en el mapa')),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
    if (chosen == null || !mounted) return;
    setState(() => _company = chosen.isEmpty ? null : chosen);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ofKind = app.vehiculos.where((v) => v.tipo == _kind).toList();
    final categories = [
      _all,
      _favorites,
      ...{for (final v in ofKind) v.categoria},
    ];
    final category = categories.contains(_category) ? _category : _all;
    final query = _search.text.trim().toLowerCase();
    final companies = {
      for (final v in ofKind)
        if (v.companyName != null) v.companyName!,
    };
    final company = companies.contains(_company) ? _company : null;
    final vehicles = ofKind.where((v) {
      if (company != null && v.companyName != company) return false;
      final categoryMatch =
          category == _all ||
          (category == _favorites
              ? app.favoritos.contains(v.id)
              : v.categoria == category);
      final textMatch =
          query.isEmpty ||
          '${v.nombre} ${v.marca} ${v.categoria} ${v.companyName ?? ''}'
              .toLowerCase()
              .contains(query);
      return categoryMatch && textMatch;
    }).toList();
    final days = _dates?.duration.inDays;
    final carCount = app.vehiculos.where((v) => v.tipo == 'car').length;
    final motoCount = app.vehiculos.where((v) => v.tipo == 'motorcycle').length;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeHero(
          searchController: _search,
          userName: app.usuario.nombre,
          onChanged: (_) => setState(() {}),
          onClear: () {
            _search.clear();
            setState(() {});
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<String>(
            key: const ValueKey('vehicle-kind'),
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            segments: [
              ButtonSegment(
                value: 'car',
                icon: const Icon(Icons.directions_car_outlined, size: 18),
                label: Text('${tr(context, 'Autos')} · $carCount'),
              ),
              ButtonSegment(
                value: 'motorcycle',
                icon: const Icon(Icons.two_wheeler_outlined, size: 18),
                label: Text('${tr(context, 'Motos')} · $motoCount'),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (value) => setState(() {
              _kind = value.first;
              _category = _all;
              _company = null;
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: TripSummaryCard(
            pickup:
                company ??
                (companies.isEmpty
                    ? tr(context, 'Eliges la empresa al reservar')
                    : companies.length == 1
                    ? companies.first
                    : tr(context, 'Todas las empresas (${companies.length})')),
            onPickPickup: companies.isEmpty ? null : () => _pickCompany(ofKind),
            dates: _dates == null
                ? null
                : '${_date(_dates!.start)} — ${_date(_dates!.end)} · ${tr(context, '$days día(s)')}',
            onPickDates: _pickDates,
            onClearDates: _dates == null
                ? null
                : () => setState(() => _dates = null),
          ),
        ),
        SizedBox(
          height: 62,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final value = categories[index];
              final selected = value == category;
              return ChoiceChip(
                avatar: value == _favorites
                    ? Icon(
                        selected
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 16,
                      )
                    : null,
                label: Text(tr(context, value)),
                selected: selected,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _category = value),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  tr(
                    context,
                    _kind == 'car' ? 'Autos disponibles' : 'Motos disponibles',
                  ),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                tr(context, '${vehicles.length} resultado(s)'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 700;
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: header,
                ),
              ),
            ),
            if (vehicles.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 40, 32, 40),
                  child: Text(
                    tr(
                      context,
                      category == _favorites
                          ? 'Aún no guardas favoritos. Toca el corazón de un vehículo para verlo aquí.'
                          : 'No encontramos vehiculos con esos filtros.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else if (!wide)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.builder(
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) => VehicleCard(
                    vehicle: vehicles[index],
                    initialRange: _dates,
                    compact: false,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 440,
                    mainAxisExtent: 410 + (scale - 1).clamp(0, 2) * 160,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) => VehicleCard(
                    vehicle: vehicles[index],
                    initialRange: _dates,
                    compact: false,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Resumen del viaje: dónde se recoge y qué fechas se cotizan.
class TripSummaryCard extends StatelessWidget {
  const TripSummaryCard({
    super.key,
    required this.pickup,
    required this.dates,
    required this.onPickDates,
    this.onClearDates,
    this.onPickPickup,
  });
  final String pickup;
  final String? dates;
  final VoidCallback onPickDates;
  final VoidCallback? onPickPickup;
  final VoidCallback? onClearDates;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final label = text.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    final value = text.titleSmall?.copyWith(fontWeight: FontWeight.w800);
    Widget badge(IconData icon) => Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 19, color: scheme.onPrimaryContainer),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            InkWell(
              key: const ValueKey('home-pickup'),
              borderRadius: BorderRadius.circular(12),
              onTap: onPickPickup,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    badge(Icons.location_on_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr(context, 'Lugar de recojo'), style: label),
                          Text(
                            pickup,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: value,
                          ),
                        ],
                      ),
                    ),
                    if (onPickPickup != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            InkWell(
              key: const ValueKey('home-dates'),
              borderRadius: BorderRadius.circular(12),
              onTap: onPickDates,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    badge(Icons.calendar_month_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr(context, 'Fechas'), style: label),
                          Text(
                            dates ??
                                tr(
                                  context,
                                  'Elige tus fechas para ver el total',
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: value,
                          ),
                        ],
                      ),
                    ),
                    if (onClearDates != null)
                      IconButton(
                        tooltip: tr(context, 'Quitar fechas'),
                        onPressed: onClearDates,
                        icon: const Icon(Icons.close_rounded),
                      )
                    else
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.vehicle,
    this.initialRange,
    this.compact = true,
  });
  final Vehiculo vehicle;
  final DateTimeRange? initialRange;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return VehiculoCard(
      compact: compact,
      vehicle: vehicle,
      days: initialRange?.duration.inDays,
      favorite: app.favoritos.contains(vehicle.id),
      onTap: () => Navigator.push(
        context,
        premiumPageRoute(
          DetalleScreen(vehicle: vehicle, initialRange: initialRange),
        ),
      ),
      onFavorite: () async {
        await app.alternarFavorito(vehicle.id);
        if (context.mounted && app.error != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(tr(context, app.error!))));
        }
      },
    );
  }
}

class DetalleScreen extends StatefulWidget {
  const DetalleScreen({super.key, required this.vehicle, this.initialRange});
  final Vehiculo vehicle;
  final DateTimeRange? initialRange;
  @override
  State<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends State<DetalleScreen> {
  Vehiculo get vehicle => widget.vehicle;
  late DateTimeRange _range = _initialDates();
  bool _booking = false;

  DateTimeRange _initialDates() {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = widget.initialRange;
    if (initial != null &&
        !initial.start.isBefore(today) &&
        initial.duration.inDays >= 1 &&
        initial.duration.inDays <= 90 &&
        !initial.end.isAfter(today.add(const Duration(days: 365)))) {
      return initial;
    }
    return DateTimeRange(
      start: today.add(const Duration(days: 1)),
      end: today.add(const Duration(days: 2)),
    );
  }

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: _range.start.isBefore(today) ? null : _range,
      helpText: tr(context, 'Selecciona salida y entrega'),
      saveText: tr(context, 'Guardar fechas'),
    );
    if (selected == null || !mounted) return;
    if (selected.duration.inDays < 1 || selected.duration.inDays > 90) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'El alquiler debe durar de 1 a 90 días.')),
        ),
      );
      return;
    }
    setState(() => _range = selected);
  }

  Future<void> _startBooking(AppController app) async {
    if (_booking) return;
    setState(() => _booking = true);
    try {
      await _book(context, app);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(context, 'No se pudo continuar. Inténtalo de nuevo.'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final favorite = app.favoritos.contains(vehicle.id);
    final charges = vehicle.isPublishedListing
        ? const RentalPricing()
        : app.tarifas;
    final total =
        (vehicle.rateForDays(_range.duration.inDays) * 100).round() *
            _range.duration.inDays +
        charges.insuranceCents +
        charges.serviceFeeCents;
    final scheme = Theme.of(context).colorScheme;
    return AnalyticsScreen(
      analytics: app.analytics,
      screen: AppScreen.vehicleDetail,
      onShown: () =>
          unawaited(app.analytics.vehicleViewed(vehicle.id, vehicle.tipo)),
      child: Scaffold(
        appBar: CustomAppBar(
          title: Text(tr(context, 'Detalle del vehículo')),
          actions: [
            IconButton(
              tooltip: tr(
                context,
                favorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
              ),
              onPressed: () async {
                await app.alternarFavorito(vehicle.id);
                if (context.mounted && app.error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr(context, app.error!))),
                  );
                }
              },
              icon: Icon(
                favorite ? Icons.favorite : Icons.favorite_border,
                color: favorite ? AppTheme.favorite(context) : null,
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                DetailVehicleHero(vehicle: vehicle),
                const SizedBox(height: 20),
                FadeSlideIn(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(context, vehicle.nombre),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              tr(
                                context,
                                '${vehicle.categoria} · ${vehicle.marca}',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tr(
                              context,
                              vehicle.priceLabel(_range.duration.inDays),
                            ),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(tr(context, 'por día')),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: StatusPill(
                    'Disponibilidad por confirmar',
                    kind: StatusKind.next,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  tr(context, 'Características'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) => Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final spec in <(IconData, String, String)>[
                        (
                          Icons.people_outline,
                          'Capacidad',
                          vehicle.capacityConfirmed
                              ? '${vehicle.asientos} plazas'
                              : 'Consultar acompañante',
                        ),
                        (
                          Icons.settings_outlined,
                          'Transmisión',
                          switch (vehicle.transmision) {
                            'Automatic' => 'Automática',
                            _ => vehicle.transmision,
                          },
                        ),
                        (
                          Icons.local_gas_station_outlined,
                          'Combustible',
                          switch (vehicle.combustible) {
                            'Gasoline' => 'Gasolina',
                            'Electric' => 'Eléctrico',
                            _ => vehicle.combustible,
                          },
                        ),
                        if (vehicle.cilindradaCc != null)
                          (
                            Icons.speed_outlined,
                            'Cilindrada',
                            '${vehicle.cilindradaCc} cc',
                          )
                        else
                          (
                            Icons.category_outlined,
                            'Categoría',
                            vehicle.categoria,
                          ),
                      ])
                        SizedBox(
                          width: (constraints.maxWidth - 10) / 2,
                          child: _VehicleSpec(
                            icon: spec.$1,
                            label: spec.$2,
                            value: spec.$3,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  tr(context, 'Condiciones del alquiler'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const _VehicleCondition(
                  icon: Icons.shield_outlined,
                  title: 'Seguro y cobertura',
                  detail: 'La empresa debe confirmar cobertura y deducible.',
                ),
                const _VehicleCondition(
                  icon: Icons.route_outlined,
                  title: 'Kilometraje',
                  detail:
                      'Consulta el límite y el costo por kilómetro adicional.',
                ),
                const _VehicleCondition(
                  icon: Icons.event_available_outlined,
                  title: 'Cancelación',
                  detail:
                      'Solicita las condiciones antes de aceptar el alquiler.',
                ),
                const SizedBox(height: 22),
                Text(
                  tr(context, 'Empresa y recojo'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: Text(
                      tr(
                        context,
                        vehicle.companyName ??
                            'Selecciona tu empresa de recojo',
                      ),
                    ),
                    subtitle: Text(
                      tr(
                        context,
                        vehicle.branchName ??
                            'Elige el local en el mapa al continuar.',
                      ),
                    ),
                  ),
                ),
                if (vehicle.sourceUrl != null) ...[
                  Text(
                    tr(
                      context,
                      'Publicación consultada: ${vehicle.observedOn}. Confirma precio, stock y sede antes del recojo.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri.parse(vehicle.sourceUrl!)),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(tr(context, 'Ver fuente del vehículo')),
                  ),
                ],
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    key: const ValueKey('rental-dates'),
                    enabled: !_booking,
                    leading: const Icon(Icons.calendar_month_outlined),
                    title: Text(
                      tr(
                        context,
                        '${_date(_range.start)} — ${_date(_range.end)}',
                      ),
                    ),
                    subtitle: Text(
                      tr(
                        context,
                        '${_range.duration.inDays} día(s) de alquiler',
                      ),
                    ),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: _pickDates,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr(
                    context,
                    vehicle.isPublishedListing
                        ? 'Tarifa base publicada. Seguro, garantía y cargos adicionales: confirmar con la empresa.'
                        : 'Seguro: S/ ${app.tarifas.insurance.toStringAsFixed(2)} · Tasa de servicio: S/ ${app.tarifas.serviceFee.toStringAsFixed(2)}',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    context,
                    'Cotización referencial. La empresa confirma disponibilidad, condiciones y precio final.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Material(
          elevation: 8,
          color: scheme.surface,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(context, 'Total estimado'),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              tr(
                                context,
                                '${vehicle.priceLabel(_range.duration.inDays)} × ${_range.duration.inDays} día(s)',
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        child: Text(
                          tr(
                            context,
                            '${vehicle.currencySymbol} ${(total / 100).toStringAsFixed(2)}',
                          ),
                          key: ValueKey(total),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('pickup-company'),
                      onPressed: _booking ? null : () => _startBooking(app),
                      icon: _booking
                          ? const Icon(Icons.hourglass_top_rounded)
                          : const Icon(Icons.arrow_forward_rounded),
                      iconAlignment: IconAlignment.end,
                      label: Text(
                        tr(context, _booking ? 'Continuando…' : 'Continuar'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Abre "Tu reserva": todos los pasos en una sola pantalla.
  Future<void> _book(BuildContext context, AppController app) async {
    if (_range.start.isBefore(DateUtils.dateOnly(DateTime.now()))) {
      await _pickDates();
      return;
    }
    await Navigator.push<void>(
      context,
      premiumPageRoute(
        ReservationCheckoutScreen(vehicle: vehicle, initialRange: _range),
      ),
    );
  }
}

class FacturaScreen extends StatelessWidget {
  const FacturaScreen({
    super.key,
    required this.reserva,
    this.justSent = false,
  });
  final SolicitudReserva reserva;

  /// Recién enviada: muestra la confirmación y los siguientes pasos.
  final bool justSent;

  @override
  Widget build(BuildContext context) {
    final reserva =
        AppScope.of(context).reservas
            .where((r) => r.id == this.reserva.id)
            .firstOrNull ??
        this.reserva;
    final scheme = Theme.of(context).colorScheme;
    // Recién enviada: "Listo" y el botón atrás cierran todo el flujo de
    // reserva y llevan a Reservas, no de vuelta al detalle del vehículo.
    void finish() {
      final app = AppScope.of(context);
      Navigator.of(context).popUntil((route) => route.isFirst);
      app.showReservations(highlight: reserva.id);
    }

    return AnalyticsScreen(
      analytics: AppScope.of(context).analytics,
      screen: AppScreen.receipt,
      child: PopScope(
        canPop: !justSent,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && justSent) finish();
        },
        child: Scaffold(
          appBar: CustomAppBar(
            title: Text(tr(context, 'Comprobante de alquiler')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: justSent ? AppTheme.amber : scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    justSent ? Icons.check_rounded : Icons.receipt_long_rounded,
                    size: 40,
                    color: justSent ? AppTheme.ink : scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                tr(
                  context,
                  justSent ? 'Solicitud enviada' : 'Solicitud registrada',
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (justSent) ...[
                const SizedBox(height: 6),
                Text(
                  tr(
                    context,
                    '${reserva.empresaNombre ?? 'La empresa'} revisará tu pedido del ${reserva.vehiculoNombre}. Te avisaremos cuando responda.',
                  ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                RequestTimeline(
                  steps: [
                    (
                      'Solicitud enviada',
                      reserva.approval == null
                          ? null
                          : approvalDate(reserva.approval!.acceptedAt),
                    ),
                    ('La empresa revisa disponibilidad', null),
                    (
                      'Confirmación y pago con ${reserva.paymentMethod?.label ?? 'la empresa'}',
                      null,
                    ),
                    ('Recojo · ${_date(reserva.inicio)}', null),
                  ],
                  current: 1,
                ),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 4),
              Text(
                tr(context, reserva.facturaId),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (reserva.baseOnly)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    tr(
                      context,
                      'Solo tarifa base publicada en ${reserva.currency}. Adicionales, garantía y disponibilidad por confirmar. Fuente: ${reserva.quoteContext?['sourceUrl']} · consulta ${reserva.quoteContext?['observedOn']}.',
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _InvoiceLine(label: 'País', value: reserva.pais),
                      _InvoiceLine(label: 'Cliente', value: reserva.cliente),
                      _InvoiceLine(
                        label: 'Fecha de salida',
                        value: _date(reserva.inicio),
                      ),
                      _InvoiceLine(
                        label: 'Fecha de entrega',
                        value: _date(reserva.fin),
                      ),
                      _InvoiceLine(
                        label: 'Vehículo',
                        value: reserva.vehiculoNombre,
                      ),
                      _InvoiceLine(
                        label: 'Tarifa al día',
                        value:
                            '${reserva.currencySymbol} ${reserva.tarifaDiaria.toStringAsFixed(2)}',
                      ),
                      _InvoiceLine(
                        label: 'Días de renta',
                        value: '${reserva.dias}',
                      ),
                      _InvoiceLine(
                        label: 'Seguro',
                        value: reserva.baseOnly
                            ? 'Por confirmar'
                            : '${reserva.currencySymbol} ${reserva.seguro.toStringAsFixed(2)}',
                      ),
                      _InvoiceLine(
                        label: 'Tasa de servicio',
                        value: reserva.baseOnly
                            ? 'Por confirmar'
                            : '${reserva.currencySymbol} ${reserva.tasaServicio.toStringAsFixed(2)}',
                      ),
                      if (reserva.empresaNombre != null)
                        _InvoiceLine(
                          label: 'Local de recojo',
                          value: reserva.empresaNombre!,
                        ),
                      const Divider(height: 24),
                      _InvoiceLine(
                        label: 'Forma de pago',
                        value:
                            reserva.registeredPayment?.description ??
                            reserva.paymentMethod?.label ??
                            'Por coordinar',
                      ),
                      _InvoiceLine(
                        label: 'Licencia declarada',
                        value: reserva.driverLicense == null
                            ? 'Solicitud anterior sin registro'
                            : '${reserva.driverLicense!.category} · ${reserva.driverLicense!.maskedNumber}\nPendiente de revisión',
                      ),
                      _InvoiceLine(
                        label: 'Total estimado',
                        value:
                            '${reserva.currencySymbol} ${reserva.total.toStringAsFixed(2)}',
                        emphasize: true,
                      ),
                    ],
                  ),
                ),
              ),
              if (reserva.paymentMethod case final method?) ...[
                const SizedBox(height: 12),
                PaymentCoordinationCard(
                  currency: reserva.currency,
                  method: method,
                  companyName: reserva.empresaNombre,
                  totalCents: (reserva.total * 100).round(),
                  reference: reserva.id,
                  cancelled: reserva.estado == 'cancelled',
                ),
              ],
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(context, 'Aprobación del cliente'),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (reserva.approval case final approval?) ...[
                        Text(
                          tr(
                            context,
                            'Resumen, condiciones e importe aceptados el ${approvalDate(approval.acceptedAt)}.',
                          ),
                        ),
                        if (approval.verifiedByDevice)
                          Text(
                            tr(
                              context,
                              'Confirmada con la huella o el PIN del dispositivo.',
                            ),
                          ),
                        Text(
                          tr(
                            context,
                            'Importe aceptado: ${reserva.currencySymbol} ${(approval.totalCents / 100).toStringAsFixed(2)}',
                          ),
                        ),
                        Text(
                          tr(context, 'Condiciones: ${approval.termsVersion}'),
                        ),
                        const SizedBox(height: 8),
                        Text(tr(context, ReservationApproval.requestTerms)),
                        const SizedBox(height: 8),
                        Text(tr(context, approval.acceptedAmountTerms)),
                      ] else
                        Text(
                          tr(
                            context,
                            'Solicitud anterior sin constancia de aceptación. No se ha marcado como aprobada.',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  context,
                  'Comprobante interno de la solicitud aceptada por el cliente. La disponibilidad y el pago deben coordinarse directamente con la empresa. Este documento no acredita pago ni es una factura tributaria.',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await ReceiptPdf.share(
                      reserva,
                      languageCode: Localizations.localeOf(context)
                          .languageCode,
                    );
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr(
                              context,
                              'No se pudo exportar el PDF. Inténtalo nuevamente.',
                            ),
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(tr(context, 'Descargar o compartir PDF')),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: justSent ? finish : () => Navigator.pop(context),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  tr(context, justSent ? 'Ver mis reservas' : 'Listo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceLine extends StatelessWidget {
  const _InvoiceLine({
    required this.label,
    required this.value,
    this.emphasize = false,
  });
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            tr(context, label),
            style: TextStyle(
              color: emphasize
                  ? null
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: emphasize ? FontWeight.bold : null,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            tr(context, value),
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: emphasize ? 18 : 14,
            ),
          ),
        ),
      ],
    ),
  );
}

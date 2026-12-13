part of '../main.dart';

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
    final app = AppScope.of(context);
    final vehicles = app.filtrar(marca: _brand, query: _search.text);
    return Column(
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _dates == null
                      ? 'Elige las fechas al ver el vehículo'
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
                    saveText: 'Guardar fechas',
                    helpText: 'Selecciona salida y entrega',
                    lastDate: now.add(const Duration(days: 365)),
                    initialDateRange:
                        _dates != null && !_dates!.start.isBefore(now)
                        ? _dates
                        : null,
                  );
                  if (chosen != null) {
                    setState(() => _dates = chosen);
                  }
                },
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: const Text('Fechas'),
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
              final selected = _brand == brand;
              final dark = Theme.of(context).brightness == Brightness.dark;
              return ChoiceChip(
                label: Text(
                  brand == 'Motos' ? 'Motos' : brand,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : dark
                        ? AppTheme.chipTextDark
                        : AppTheme.chipTextLight,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                selected: selected,
                selectedColor: AppTheme.navy,
                backgroundColor: dark
                    ? Theme.of(context).colorScheme.surfaceContainerLow
                    : AppTheme.paleBlue,
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: selected
                      ? Colors.transparent
                      : dark
                      ? Theme.of(context).colorScheme.outlineVariant
                            .withValues(alpha: .45)
                      : AppTheme.chipTextLight,
                ),
                materialTapTargetSize: MaterialTapTargetSize.padded,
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
                  itemBuilder: (context, index) => VehicleCard(
                    vehicle: vehicles[index],
                    initialRange: _dates,
                  ),
                ),
        ),
      ],
    );
  }
}

class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.vehicle, this.initialRange});
  final Vehiculo vehicle;
  final DateTimeRange? initialRange;
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return VehiculoCard(
      vehicle: vehicle,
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
              .showSnackBar(SnackBar(content: Text(app.error!)));
        }
      },
    );
  }
}

class DetalleScreen extends StatelessWidget {
  const DetalleScreen({super.key, required this.vehicle, this.initialRange});
  final Vehiculo vehicle;
  final DateTimeRange? initialRange;
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final favorite = app.favoritos.contains(vehicle.id);
    return AnalyticsScreen(
      analytics: app.analytics,
      screen: AppScreen.vehicleDetail,
      onShown: () =>
          unawaited(app.analytics.vehicleViewed(vehicle.id, vehicle.tipo)),
      child: Scaffold(
        appBar: CustomAppBar(
          title: const Text('Detalle del vehiculo'),
          actions: [
            IconButton(
              onPressed: () async {
                await app.alternarFavorito(vehicle.id);
                if (context.mounted && app.error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No se pudo guardar el favorito. Intentalo de nuevo.',
                      ),
                    ),
                  );
                }
              },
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
            DetailVehicleHero(vehicle: vehicle),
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
                if (vehicle.cilindradaCc != null)
                  Chip(
                    avatar: const Icon(Icons.speed_outlined),
                    label: Text('${vehicle.cilindradaCc} cc'),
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
                    Text(
                      'S/ ${vehicle.precioDiario.toStringAsFixed(2)} por dia',
                    ),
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
      ),
    );
  }

  Future<void> _book(BuildContext context, AppController app) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      saveText: 'Guardar fechas',
      helpText: 'Selecciona salida y entrega',
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange:
          initialRange != null &&
              initialRange!.duration.inDays > 0 &&
              !initialRange!.start.isBefore(today) &&
              !initialRange!.end.isAfter(today.add(const Duration(days: 365)))
          ? initialRange
          : DateTimeRange(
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
    final license = await showBookingLicensePicker(
      context,
      controller: app,
      vehicleKind: vehicle.tipo,
      start: range.start,
      end: range.end,
    );
    if (license == null || !context.mounted) return;
    final customer = await showDialog<DatosCliente>(
      context: context,
      builder: (_) => DatosClienteDialog(profile: app.perfil),
    );
    if (customer == null || !context.mounted) return;
    final company = await Navigator.push<RentalCompany>(
      context,
      MaterialPageRoute(
        builder: (_) => CompanyPickerScreen(kind: vehicle.tipo),
      ),
    );
    if (company == null || !context.mounted) return;
    final payment = await showPaymentMethodPicker(
      context,
      initial: app.metodoPagoPreferido,
    );
    if (payment == null || !context.mounted) return;
    final quote =
        ((vehicle.precioDiario * 100).round() * range.duration.inDays +
            app.tarifas.insuranceCents +
            app.tarifas.serviceFeeCents) /
        100;
    final approval = await showDialog<ReservationApproval>(
      context: context,
      builder: (_) => ReservationReviewDialog(
        summary: [
          'Cliente: ${customer.nombre} (${customer.pais})\nVehículo: ${vehicle.nombre}\nSalida: ${_date(range.start)} · entrega: ${_date(range.end)}\nTarifa: S/ ${vehicle.precioDiario.toStringAsFixed(2)} por día · ${range.duration.inDays} día(s)\nSeguro: S/ ${app.tarifas.insurance.toStringAsFixed(2)}\nTasa de servicio: S/ ${app.tarifas.serviceFee.toStringAsFixed(2)}\nTotal estimado: S/ ${quote.toStringAsFixed(2)}\nLicencia: ${license.category} · ${license.maskedNumber}\nPendiente de revisión por la empresa.\nLocal: ${company.name}\n${company.address}\n\nLa solicitud se guardará en este dispositivo. No se enviará a la empresa ni confirma disponibilidad.',
          '\nPago: ${payment.label}\n${payment.instructions}',
        ].join(),
        totalCents: (quote * 100).round(),
      ),
    );
    if (approval == null || !context.mounted) return;
    try {
      if (customer.recordar) {
        await app.saveProfile(
          RentalProfile(
            name: customer.nombre,
            country: customer.pais,
            documentType: app.perfil?.documentType ?? 'DNI',
            documentNumber: app.perfil?.documentNumber ?? '',
            phone: app.perfil?.phone ?? '',
            email: app.perfil?.email ?? '',
            address: app.perfil?.address ?? '',
          ),
        );
      } else if (app.perfil != null) {
        await app.clearProfile();
      }
      final saved = await app.createReservation(
        vehicle: vehicle,
        start: range.start,
        end: range.end,
        company: company,
        customerName: customer.nombre,
        country: customer.pais,
        paymentMethod: payment,
        licenseId: license.id,
        approval: approval,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Solicitud guardada en este dispositivo. A\u00fan no se envi\u00f3 a la empresa.',
            ),
          ),
        );
        Navigator.pushReplacement<void, void>(
          context,
          MaterialPageRoute(builder: (_) => FacturaScreen(reserva: saved)),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar la solicitud: $error')),
        );
      }
    }
  }
}

class DatosCliente {
  const DatosCliente({
    required this.nombre,
    required this.pais,
    required this.recordar,
  });
  final String nombre;
  final String pais;
  final bool recordar;
}

class DatosClienteDialog extends StatefulWidget {
  const DatosClienteDialog({super.key, this.profile});
  final RentalProfile? profile;

  @override
  State<DatosClienteDialog> createState() => _DatosClienteDialogState();
}

class _DatosClienteDialogState extends State<DatosClienteDialog> {
  static const _countries = [
    'Perú',
    'Argentina',
    'Bolivia',
    'Brasil',
    'Chile',
    'Colombia',
    'Ecuador',
    'México',
    'Paraguay',
    'Uruguay',
    'Estados Unidos',
    'España',
  ];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _country = 'Perú';
  bool _remember = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    if (profile != null) {
      _nameController.text = profile.name;
      _country = _countries.contains(profile.country)
          ? profile.country
          : 'Perú';
      _remember = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Datos para la reserva'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre del cliente',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) =>
                  (value?.trim().length ?? 0) < 2 ? 'Escribe tu nombre.' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _country,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'País',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: [
                for (final country in _countries)
                  DropdownMenuItem(value: country, child: Text(country)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _country = value);
              },
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _remember,
              onChanged: (value) => setState(() => _remember = value ?? false),
              title: const Text('Recordar estos datos en este dispositivo'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton.icon(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(
            context,
            DatosCliente(
              nombre: _nameController.text.trim(),
              pais: _country,
              recordar: _remember,
            ),
          );
        },
        icon: const Icon(Icons.arrow_forward),
        label: const Text('Continuar'),
      ),
    ],
  );
}

class FacturaScreen extends StatelessWidget {
  const FacturaScreen({super.key, required this.reserva});
  final SolicitudReserva reserva;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnalyticsScreen(
      analytics: AppScope.of(context).analytics,
      screen: AppScreen.receipt,
      child: Scaffold(
        appBar: CustomAppBar(title: const Text('Comprobante de alquiler')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 34,
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: 34,
                  color: scheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Solicitud registrada',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              reserva.facturaId,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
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
                      value: 'S/ ${reserva.tarifaDiaria.toStringAsFixed(2)}',
                    ),
                    _InvoiceLine(
                      label: 'Días de renta',
                      value: '${reserva.dias}',
                    ),
                    _InvoiceLine(
                      label: 'Seguro',
                      value: 'S/ ${reserva.seguro.toStringAsFixed(2)}',
                    ),
                    _InvoiceLine(
                      label: 'Tasa de servicio',
                      value: 'S/ ${reserva.tasaServicio.toStringAsFixed(2)}',
                    ),
                    if (reserva.empresaNombre != null)
                      _InvoiceLine(
                        label: 'Local de recojo',
                        value: reserva.empresaNombre!,
                      ),
                    const Divider(height: 24),
                    _InvoiceLine(
                      label: 'Forma de pago',
                      value: reserva.paymentMethod?.label ?? 'Por coordinar',
                    ),
                    _InvoiceLine(
                      label: 'Licencia declarada',
                      value: reserva.driverLicense == null
                          ? 'Solicitud anterior sin registro'
                          : '${reserva.driverLicense!.category} · ${reserva.driverLicense!.maskedNumber}\nPendiente de revisión',
                    ),
                    _InvoiceLine(
                      label: 'Total estimado',
                      value: 'S/ ${reserva.total.toStringAsFixed(2)}',
                      emphasize: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Aprobación del cliente',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (reserva.approval case final approval?) ...[
                      Text(
                        'Resumen, condiciones e importe aceptados el ${approvalDate(approval.acceptedAt)}.',
                      ),
                      Text(
                        'Importe aceptado: S/ ${(approval.totalCents / 100).toStringAsFixed(2)}',
                      ),
                      Text('Condiciones: ${approval.termsVersion}'),
                      const SizedBox(height: 8),
                      const Text(ReservationApproval.requestTerms),
                      const SizedBox(height: 8),
                      const Text(ReservationApproval.amountTerms),
                    ] else
                      const Text(
                        'Solicitud anterior sin constancia de aceptación. No se ha marcado como aprobada.',
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Comprobante de una solicitud de prueba. El alquiler queda pendiente de confirmación de la empresa y este documento no es una factura tributaria.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Listo'),
            ),
          ],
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
            label,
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
            value,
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

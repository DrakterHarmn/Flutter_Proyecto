part of '../main.dart';

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({
    super.key,
    this.openHistoryRequest = 0,
    this.highlightId,
  });
  final int openHistoryRequest;

  /// Solicitud recién enviada: se muestra en Próximas y se resalta.
  final String? highlightId;
  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

/// Una reserva está "en curso" mientras no se cancele, no se registre la
/// devolución y no haya pasado su fecha de fin. Todo lo demás es historial.
bool isActiveReservation(SolicitudReserva r, DateTime now) =>
    r.estado != 'cancelled' && r.estado != 'completed' && r.fin.isAfter(now);

class _ReservasScreenState extends State<ReservasScreen> {
  String _tab = 'active';
  @override
  void didUpdateWidget(covariant ReservasScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.openHistoryRequest != widget.openHistoryRequest) {
      setState(() => _tab = 'history');
    } else if (widget.highlightId != null &&
        oldWidget.highlightId != widget.highlightId) {
      setState(() => _tab = 'active');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final now = DateTime.now();
    final list = app.reservas
        .where(
          (r) => _tab == 'active'
              ? isActiveReservation(r, now)
              : !isActiveReservation(r, now),
        )
        .toList();
    final upcoming = app.reservas
        .where((r) => isActiveReservation(r, now))
        .length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: 'active',
                  label: Text(
                    '${tr(context, 'Próximas')} · $upcoming',
                    maxLines: 1,
                  ),
                ),
                ButtonSegment(
                  value: 'history',
                  label: Text(tr(context, 'Historial'), maxLines: 1),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Row(
            children: [
              Icon(
                app.cloudEnabled
                    ? Icons.cloud_done_outlined
                    : Icons.phone_android,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tr(
                    context,
                    app.cloudEnabled
                        ? 'Guardadas en tu cuenta'
                        : 'Guardadas en este dispositivo',
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: app.reservasCargando && app.reservas.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : app.errorReservas != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.storage_outlined, size: 40),
                        const SizedBox(height: 16),
                        Text(
                          tr(context, app.errorReservas!),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: app.reservasCargando
                              ? null
                              : app.refreshReservations,
                          icon: const Icon(Icons.refresh),
                          label: Text(tr(context, 'Volver a cargar reservas')),
                        ),
                      ],
                    ),
                  ),
                )
              : list.isEmpty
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
                      highlighted: list[index].id == widget.highlightId,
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
        title: Text(tr(context, 'Cancelar solicitud')),
        content: Text(
          tr(
            context,
            'Se cancelará la solicitud guardada en tu cuenta. Si coordinaste el alquiler con la empresa, comunícale la cancelación directamente.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'Volver')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr(context, 'Cancelar solicitud')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await app.cancelReservation(item.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(tr(context, '$error'))));
      }
    }
  }
}

Future<void> _openCompanyInMaps(SolicitudReserva reservation) async {
  final query = [
    reservation.empresaNombre,
    reservation.empresaDireccion,
  ].whereType<String>().where((value) => value.trim().isNotEmpty).join(' ');
  if (query.isEmpty) return;
  await launchUrl(
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query}),
    mode: LaunchMode.externalApplication,
  );
}

/// Abre el seguimiento en vivo hacia la sede de recojo de la reserva.
void _openPickupRoute(BuildContext context, SolicitudReserva r) {
  final app = AppScope.of(context);
  final catalog = app.companyCatalog
      .where((c) => c.id == r.lugarId)
      .firstOrNull;
  final found = app.empresas.where((c) => c.id == r.lugarId).firstOrNull;
  final location = catalog != null
      ? ll.LatLng(catalog.latitude, catalog.longitude)
      : found != null
      ? ll.LatLng(found.latitude, found.longitude)
      : null;
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => PickupRouteScreen(
        companyName: r.empresaNombre ?? 'Empresa de recojo',
        companyAddress: r.empresaDireccion,
        companyLocation: location,
      ),
    ),
  );
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.reservation,
    required this.onCancel,
    this.highlighted = false,
  });
  final SolicitudReserva reservation;
  final VoidCallback onCancel;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    final r = reservation, scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final active = isActiveReservation(r, DateTime.now());
    final pending = r.estado == 'request_pending' && active;
    final status = pending
        ? ReservationStatus.pending
        : r.estado == 'cancelled'
        ? ReservationStatus.cancelled
        : ReservationStatus.finished;
    // La reserva trae su propia foto: sirve aunque el vehículo ya no esté
    // en el catálogo (archivado o retirado por la empresa).
    final image = r.imagen.isNotEmpty
        ? r.imagen
        : AppScope.of(context).vehiculos
                  .where((v) => v.id == r.vehiculoId)
                  .firstOrNull
                  ?.imagen ??
              '';
    final placeholder = ColoredBox(
      color: scheme.surfaceContainer,
      child: Icon(
        r.tipo == 'motorcycle'
            ? Icons.two_wheeler_rounded
            : Icons.directions_car_rounded,
        color: scheme.onSurfaceVariant,
      ),
    );
    Widget date(String label, DateTime value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, label),
            style: text.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tr(context, _date(value)),
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.primary, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 76,
                    height: 58,
                    child: image.isEmpty
                        ? placeholder
                        : Image.asset(
                            image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => placeholder,
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(context, r.vehiculoNombre),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (r.empresaNombre != null)
                        Text(
                          tr(context, r.empresaNombre!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ReservationStatusBadge(status),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTheme.radiusButton),
              ),
              child: Row(
                children: [date('Recojo', r.inicio), date('Devolución', r.fin)],
              ),
            ),
            if (pending) ...[
              const SizedBox(height: 12),
              Text(
                tr(
                  context,
                  'Esperando que la empresa confirme. No pagues hasta recibir la confirmación.',
                ),
                style: text.bodySmall?.copyWith(height: 1.4),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              tr(
                context,
                'Pago: ${r.paymentMethod?.label ?? 'Por coordinar'} · Sin verificar',
              ),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${r.currencySymbol} ${r.total.toStringAsFixed(2)}',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        tr(context, '${r.dias} día(s)'),
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (pending) ...[
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                    onPressed: onCancel,
                    child: Text(tr(context, 'Cancelar')),
                  ),
                  const SizedBox(width: 8),
                ],
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FacturaScreen(reserva: r),
                    ),
                  ),
                  child: Text(tr(context, 'Comprobante')),
                ),
              ],
            ),
            Wrap(
              spacing: 4,
              children: [
                if (r.empresaNombre?.isNotEmpty == true)
                  TextButton.icon(
                    onPressed: () => _openCompanyInMaps(r),
                    icon: const Icon(Icons.location_on_outlined, size: 18),
                    label: Text(tr(context, 'Ubicación de la empresa')),
                  ),
                if (active && r.empresaNombre?.isNotEmpty == true)
                  TextButton.icon(
                    onPressed: () => _openPickupRoute(context, r),
                    icon: const Icon(Icons.navigation_outlined, size: 18),
                    label: Text(tr(context, 'Cómo llegar en vivo')),
                  ),
                // En el historial sigue disponible para consultar las actas.
                if (r.estado != 'cancelled' && VehicleInspectionStore.supported)
                  TextButton.icon(
                    onPressed: () {
                      final app = AppScope.of(context);
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VehicleInspectionScreen(
                            reservation: r,
                            store: VehicleInspectionStore(ownerId: app.ownerId),
                            onReturned: () => app.completeReservation(r.id),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.fact_check_outlined, size: 18),
                    label: Text(
                      tr(
                        context,
                        r.estado == 'completed'
                            ? 'Ver actas'
                            : 'Entrega y devolución',
                      ),
                    ),
                  ),
              ],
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
    final app = AppScope.of(context);
    final list = app.vehiculosFavoritos;
    if (list.isEmpty) {
      return const _EmptyState(
        icon: Icons.favorite_border,
        message: 'Guarda autos o motos con el corazon para verlos aqui.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          tr(context, 'Tus favoritos'),
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(tr(context, '${list.length} vehículos para tu próximo recorrido')),
        const SizedBox(height: 20),
        for (final vehicle in list)
          VehicleCard(vehicle: vehicle, compact: false),
      ],
    );
  }
}

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});
  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  final _insuranceController = TextEditingController();
  final _serviceFeeController = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final app = AppScope.of(context);
    _insuranceController.text = app.tarifas.insurance.toStringAsFixed(2);
    _serviceFeeController.text = app.tarifas.serviceFee.toStringAsFixed(2);
    _initialized = true;
  }

  @override
  void dispose() {
    _insuranceController.dispose();
    _serviceFeeController.dispose();
    super.dispose();
  }

  Future<void> _savePricing(AppController app) async {
    final insurance = double.tryParse(
      _insuranceController.text.trim().replaceAll(',', '.'),
    );
    final serviceFee = double.tryParse(
      _serviceFeeController.text.trim().replaceAll(',', '.'),
    );
    if (insurance == null ||
        serviceFee == null ||
        insurance < 0 ||
        serviceFee < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'Ingresa cargos válidos de cero o más.')),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await app.savePricing(
        RentalPricing(
          insuranceCents: (insurance * 100).round(),
          serviceFeeCents: (serviceFee * 100).round(),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(context, 'Tarifas guardadas en este dispositivo.'),
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(context, 'No se pudieron guardar las tarifas: $error'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Configuración'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tr(context, 'Tema'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: app.themeMode,
            onChanged: (value) {
              if (value != null) app.changeTheme(value);
            },
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'system',
                  title: Text(tr(context, 'Según el sistema')),
                ),
                RadioListTile<String>(
                  value: 'light',
                  title: Text(tr(context, 'Claro')),
                ),
                RadioListTile<String>(
                  value: 'dark',
                  title: Text(tr(context, 'Oscuro')),
                ),
              ],
            ),
          ),
          const Divider(),
          Text(
            tr(context, 'Cargos por reserva'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              context,
              'Importes de demostración en soles. Se suman una vez al total; no representan precios aprobados por una empresa.',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _insuranceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: tr(context, 'Seguro por reserva (S/)'),
              prefixIcon: Icon(Icons.shield_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _serviceFeeController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: tr(context, 'Tasa de servicio (S/)'),
              prefixIcon: Icon(Icons.receipt_long_outlined),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _saving ? null : () => _savePricing(app),
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(tr(context, 'Guardar cargos')),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.storage_outlined),
            title: Text(tr(context, 'Almacenamiento local')),
            subtitle: Text(
              tr(
                context,
                'Favoritos, solicitudes, perfil, tema y tarifas se guardan en este dispositivo. No se sincronizan con otros dispositivos.',
              ),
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
          Text(tr(context, message), textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

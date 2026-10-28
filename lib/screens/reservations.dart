part of '../main.dart';

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({super.key, this.openHistoryRequest = 0});
  final int openHistoryRequest;
  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

class _ReservasScreenState extends State<ReservasScreen> {
  String _tab = 'active';
  @override
  void didUpdateWidget(covariant ReservasScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.openHistoryRequest != widget.openHistoryRequest) {
      setState(() => _tab = 'history');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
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
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'active',
                  label: Text('Activas', maxLines: 1),
                ),
                ButtonSegment(
                  value: 'history',
                  label: Text('Historial', maxLines: 1),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Guardadas en este dispositivo'),
              subtitle: const Text(
                'Son solicitudes de prueba y no se envían a la empresa ni confirman disponibilidad.',
              ),
            ),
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
                        Text(app.errorReservas!, textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: app.reservasCargando
                              ? null
                              : app.refreshReservations,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Volver a cargar reservas'),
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
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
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

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation, required this.onCancel});
  final SolicitudReserva reservation;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final pending = reservation.estado == 'request_pending';
    final statusLabel = pending
        ? 'Pendiente'
        : reservation.estado == 'cancelled'
        ? 'Cancelada'
        : 'Finalizada (demostracion)';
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Chip(label: Text(statusLabel)),
            const SizedBox(height: 8),
            Text(
              '${_date(reservation.inicio)} - ${_date(reservation.fin)} · ${reservation.dias} día(s)',
            ),
            Text('S/ ${reservation.total.toStringAsFixed(2)} estimado'),
            if (reservation.approval != null)
              Text(
                'Aceptada por el cliente: ${approvalDate(reservation.approval!.acceptedAt)}',
              ),
            Text(
              'Pago: ${reservation.paymentMethod?.label ?? 'Por coordinar'}',
            ),
            if (reservation.empresaNombre != null)
              Text(reservation.empresaNombre!),
            if (reservation.driverLicense != null)
              Text(
                'Licencia: ${reservation.driverLicense!.category} · ${reservation.driverLicense!.maskedNumber} · Pendiente de revisión',
              ),
            if (reservation.empresaDireccion != null &&
                reservation.empresaDireccion!.isNotEmpty)
              Text(reservation.empresaDireccion!),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FacturaScreen(reserva: reservation),
                ),
              ),
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Ver comprobante'),
            ),
            TextButton.icon(
              onPressed: reservation.lugarId.contains('/')
                  ? () => _openCompanyInMaps(reservation)
                  : null,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Ver empresa en Google Maps'),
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
      children: [for (final vehicle in list) VehicleCard(vehicle: vehicle)],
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
        const SnackBar(content: Text('Ingresa cargos válidos de cero o más.')),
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
          const SnackBar(
            content: Text('Tarifas guardadas en este dispositivo.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudieron guardar las tarifas: $error')),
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
      appBar: AppBar(title: const Text('Configuración')),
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
                  title: Text('Según el sistema'),
                ),
                RadioListTile<String>(value: 'light', title: Text('Claro')),
                RadioListTile<String>(value: 'dark', title: Text('Oscuro')),
              ],
            ),
          ),
          const Divider(),
          const Text(
            'Cargos por reserva',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Importes de demostración en soles. Se suman una vez al total; no representan precios aprobados por una empresa.',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _insuranceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Seguro por reserva (S/)',
              prefixIcon: Icon(Icons.shield_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _serviceFeeController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Tasa de servicio (S/)',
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
            label: const Text('Guardar cargos'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.storage_outlined),
            title: Text('Almacenamiento local'),
            subtitle: Text(
              'Favoritos, solicitudes, perfil, tema y tarifas se guardan en este dispositivo. No se sincronizan con otros dispositivos.',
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

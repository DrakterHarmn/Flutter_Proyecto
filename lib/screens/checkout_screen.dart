part of '../main.dart';

/// Reserva en una sola pantalla: cuatro pasos numerados (fechas, recojo,
/// conductor y pago), importe desglosado, aceptación y envío.
class ReservationCheckoutScreen extends StatefulWidget {
  const ReservationCheckoutScreen({
    super.key,
    required this.vehicle,
    required this.initialRange,
  });
  final Vehiculo vehicle;
  final DateTimeRange initialRange;
  @override
  State<ReservationCheckoutScreen> createState() =>
      _ReservationCheckoutScreenState();
}

class _ReservationCheckoutScreenState extends State<ReservationCheckoutScreen> {
  Vehiculo get vehicle => widget.vehicle;
  late DateTimeRange _range = widget.initialRange;
  RentalCompany? _company;
  DriverLicense? _license;
  PaymentMethod? _payment;
  bool _requestAccepted = false, _amountAccepted = false;
  bool _loading = true, _sending = false;
  String? _loadError;

  final _keys = {
    for (final step in _Step.values) step: GlobalKey(debugLabel: step.name),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepare());
  }

  AppController get _app => AppScope.of(context);

  /// Rellena lo que ya se sabe: la sede del vehículo, una licencia válida y
  /// la forma de pago preferida.
  Future<void> _prepare() async {
    final app = _app;
    try {
      await app.refreshRegisteredPayments();
      await app.refreshLicenses();
    } catch (_) {
      _loadError = 'No se pudieron leer tus licencias o formas de pago. Revisa la conexión.';
    }
    if (!mounted) return;
    final branch = app.companyCatalog
        .where((c) => c.id == vehicle.branchId)
        .firstOrNull;
    setState(() {
      _company ??= branch?.asPickup(vehicle.tipo);
      _license ??= _validLicense(app);
      _payment ??= _defaultPayment(app);
      _loading = false;
    });
  }

  DriverLicense? _validLicense(AppController app) {
    final kind = LicenseVehicle.fromKind(vehicle.tipo);
    if (kind == null) return null;
    final valid =
        app.licencias
            .where((l) => l.validFor(kind, _range.start, _range.end))
            .toList()
          ..sort((a, b) => b.expiresAt!.compareTo(a.expiresAt!));
    return valid.firstOrNull;
  }

  PaymentMethod? _defaultPayment(AppController app) {
    final methods = app.availablePayments.map((a) => a.method).toList();
    if (methods.contains(app.metodoPagoPreferido)) {
      return app.metodoPagoPreferido;
    }
    return methods.firstOrNull;
  }

  bool get _profileReady {
    final p = _app.perfil;
    return p != null &&
        p.name.trim().length >= 2 &&
        p.country.trim().isNotEmpty;
  }

  bool get _licenseReady {
    final kind = LicenseVehicle.fromKind(vehicle.tipo);
    return _license != null &&
        kind != null &&
        _license!.validFor(kind, _range.start, _range.end);
  }

  bool _done(_Step step) => switch (step) {
    _Step.dates => !_range.start.isBefore(DateUtils.dateOnly(DateTime.now())),
    _Step.pickup => _company != null,
    _Step.driver => _profileReady && _licenseReady,
    _Step.payment =>
      _payment != null &&
          _app.availablePayments.any((a) => a.method == _payment),
  };

  RentalPricing get _pricing =>
      vehicle.isPublishedListing ? const RentalPricing() : _app.tarifas;

  int get _days => _range.duration.inDays;
  int get _rateCents => (vehicle.rateForDays(_days) * 100).round();
  int get _totalCents =>
      _rateCents * _days + _pricing.insuranceCents + _pricing.serviceFeeCents;
  String _money(int cents) =>
      '${vehicle.currencySymbol} ${(cents / 100).toStringAsFixed(2)}';

  // ---- Acciones de cada paso ----

  Future<void> _editDates() async {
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
    setState(() {
      _range = selected;
      // La licencia debe cubrir las nuevas fechas.
      if (!_licenseReady) _license = _validLicense(_app);
    });
  }

  Future<void> _editPickup() async {
    final company = await Navigator.push<RentalCompany>(
      context,
      MaterialPageRoute(
        builder: (_) => CompanyPickerScreen(
          kind: vehicle.tipo,
          requiredBranchId: vehicle.branchId,
        ),
      ),
    );
    if (company != null && mounted) setState(() => _company = company);
  }

  Future<void> _editProfile() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CustomerProfileScreen(controller: _app, forBooking: true),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _editLicense() async {
    final license = await showBookingLicensePicker(
      context,
      controller: _app,
      vehicleKind: vehicle.tipo,
      start: _range.start,
      end: _range.end,
    );
    if (license != null && mounted) setState(() => _license = license);
  }

  Future<void> _addPayment() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PaymentAccountsScreen(controller: _app, forBooking: true),
      ),
    );
    if (!mounted) return;
    setState(() => _payment ??= _defaultPayment(_app));
  }

  /// Lleva al usuario al primer paso pendiente.
  Future<void> _resolve(_Step step) async {
    final target = _keys[step]!.currentContext;
    if (target != null) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 280),
        alignment: .1,
      );
    }
    if (!mounted) return;
    switch (step) {
      case _Step.dates:
        await _editDates();
      case _Step.pickup:
        await _editPickup();
      case _Step.driver:
        _profileReady ? await _editLicense() : await _editProfile();
      case _Step.payment:
        if (_app.availablePayments.isEmpty) await _addPayment();
    }
  }

  Future<void> _send() async {
    final app = _app;
    final registered = app.availablePayments
        .where((a) => a.method == _payment)
        .firstOrNull;
    final profile = app.perfil;
    if (_sending || registered == null || profile == null) return;
    setState(() => _sending = true);
    try {
      // Firma de la aceptación con huella o PIN. Si el teléfono no tiene
      // bloqueo (o es la web) se envía sin la marca de verificación.
      final auth = await DeviceAuth.instance.verify(
        'Confirma con tu huella o PIN la solicitud de ${vehicle.nombre}',
      );
      if (auth.status == DeviceAuthStatus.cancelled ||
          auth.status == DeviceAuthStatus.failed) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                tr(
                  context,
                  '${auth.message ?? 'Verificación no completada.'} La solicitud no se envió.',
                ),
              ),
            ),
          );
        }
        return;
      }
      final saved = await app.createReservation(
        vehicle: vehicle,
        start: _range.start,
        end: _range.end,
        company: _company!,
        customerName: profile.name,
        country: profile.country,
        paymentMethod: _payment,
        registeredPayment: registered,
        licenseId: _license!.id,
        approval: ReservationApproval(
          acceptedAt: DateTime.now().toUtc(),
          totalCents: _totalCents,
          verifiedByDevice: auth.verified,
        ),
      );
      if (!mounted) return;
      Navigator.pushReplacement<void, void>(
        context,
        MaterialPageRoute(
          builder: (_) => FacturaScreen(reserva: saved, justSent: true),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(context, 'No se pudo enviar la solicitud: $error'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // ---- Interfaz ----

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = _Step.values.where(_done).length;
    final pending = _Step.values.where((s) => !_done(s)).toList();
    final consents = _requestAccepted && _amountAccepted;
    final profile = app.perfil;
    final registered = app.availablePayments
        .where((a) => a.method == _payment)
        .firstOrNull;
    return AnalyticsScreen(
      analytics: app.analytics,
      screen: AppScreen.checkout,
      child: Scaffold(
        appBar: AppBar(title: Text(tr(context, 'Tu reserva'))),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      _vehicleHeader(context),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr(
                                context,
                                done == _Step.values.length
                                    ? 'Todo listo para enviar'
                                    : 'Completa los pasos',
                              ),
                              style: text.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            tr(context, '$done de ${_Step.values.length}'),
                            style: text.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final step in _Step.values) ...[
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 6,
                                decoration: BoxDecoration(
                                  color: _done(step)
                                      ? AppTheme.amber
                                      : scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            if (step != _Step.values.last)
                              const SizedBox(width: 6),
                          ],
                        ],
                      ),
                      if (_loadError != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          tr(context, _loadError!),
                          style: TextStyle(color: scheme.error),
                        ),
                      ],
                      const SizedBox(height: 14),
                      _StepCard(
                        key: _keys[_Step.dates],
                        number: 1,
                        title: 'Fechas',
                        done: _done(_Step.dates),
                        actionKey: const ValueKey('checkout-dates'),
                        actionLabel: 'Cambiar',
                        onAction: _editDates,
                        child: _Line(
                          icon: Icons.calendar_month_outlined,
                          title:
                              '${_date(_range.start)} — ${_date(_range.end)}',
                          subtitle: '$_days día(s) de alquiler',
                        ),
                      ),
                      _StepCard(
                        key: _keys[_Step.pickup],
                        number: 2,
                        title: 'Recojo',
                        done: _done(_Step.pickup),
                        actionKey: const ValueKey('checkout-pickup'),
                        actionLabel: _company == null
                            ? 'Elegir empresa'
                            : 'Ver en el mapa',
                        onAction: _editPickup,
                        child: _company == null
                            ? _Line(
                                icon: Icons.storefront_outlined,
                                title: 'Elige dónde recoger el vehículo',
                                subtitle: 'Puedes buscar empresas cercanas en el mapa.',
                                muted: true,
                              )
                            : _Line(
                                icon: Icons.storefront_outlined,
                                title: _company!.name,
                                subtitle: _company!.address,
                                note:
                                    _company!.primaryType.startsWith(
                                      'published_',
                                    )
                                    ? 'Sede publicada: confirma la hora de entrega con la empresa.'
                                    : null,
                              ),
                      ),
                      _StepCard(
                        key: _keys[_Step.driver],
                        number: 3,
                        title: 'Conductor',
                        done: _done(_Step.driver),
                        actionKey: const ValueKey('checkout-driver'),
                        actionLabel: !_profileReady
                            ? 'Completar perfil'
                            : _licenseReady
                            ? 'Cambiar licencia'
                            : 'Agregar licencia',
                        onAction: _profileReady ? _editLicense : _editProfile,
                        child: Column(
                          children: [
                            _Line(
                              icon: Icons.person_outline,
                              title: _profileReady
                                  ? '${profile!.name} (${profile.country})'
                                  : 'Falta tu nombre y país',
                              subtitle: _profileReady
                                  ? 'Datos del titular de la reserva'
                                  : 'La empresa los necesita para revisar la solicitud.',
                              muted: !_profileReady,
                              onTap: _editProfile,
                            ),
                            const SizedBox(height: 10),
                            _Line(
                              icon: Icons.badge_outlined,
                              title: _licenseReady
                                  ? 'Licencia ${_license!.category} · ${_license!.maskedNumber}'
                                  : 'Licencia para ${vehicle.tipo == 'car' ? 'auto' : 'moto'} pendiente',
                              subtitle: _licenseReady
                                  ? 'Vigente hasta ${_date(_license!.expiresAt!)}'
                                  : 'Debe estar vigente hasta el ${_date(_range.end)}.',
                              muted: !_licenseReady,
                              onTap: _editLicense,
                            ),
                          ],
                        ),
                      ),
                      _StepCard(
                        key: _keys[_Step.payment],
                        number: 4,
                        title: 'Pago a la empresa',
                        done: _done(_Step.payment),
                        actionKey: const ValueKey('checkout-add-payment'),
                        actionLabel: 'Agregar',
                        onAction: _addPayment,
                        child: app.availablePayments.isEmpty
                            ? const _Line(
                                icon: Icons.payments_outlined,
                                title: 'Agrega cómo pagarás',
                                subtitle: 'Yape, Plin, tarjeta o efectivo. La app no realiza cobros.',
                                muted: true,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final account
                                          in app.availablePayments)
                                        ChoiceChip(
                                          key: ValueKey(
                                            'checkout-pay-${account.method.id}',
                                          ),
                                          label: Text(
                                            tr(context, account.method.label),
                                          ),
                                          selected: _payment == account.method,
                                          onSelected: (_) => setState(
                                            () => _payment = account.method,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (registered != null) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      tr(
                                        context,
                                        '${registered.description}\n${registered.method.instructions}',
                                      ),
                                      style: text.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                      ),
                      const SizedBox(height: 4),
                      _amountCard(context),
                      const SizedBox(height: 14),
                      Text(
                        tr(context, 'Tu aprobación'),
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      CheckboxListTile(
                        key: const ValueKey('checkout-accept-request'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _requestAccepted,
                        onChanged: (v) =>
                            setState(() => _requestAccepted = v ?? false),
                        title: Text(
                          tr(context, ReservationApproval.requestTerms),
                          style: text.bodySmall?.copyWith(height: 1.4),
                        ),
                      ),
                      CheckboxListTile(
                        key: const ValueKey('checkout-accept-amount'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _amountAccepted,
                        onChanged: (v) =>
                            setState(() => _amountAccepted = v ?? false),
                        title: Text(
                          tr(context, ReservationApproval.amountTerms),
                          style: text.bodySmall?.copyWith(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        bottomNavigationBar: _loading
            ? null
            : _bottomBar(context, pending, consents),
      ),
    );
  }

  Widget _vehicleHeader(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 96,
                height: 68,
                child: vehicle.imagen.isEmpty
                    ? ColoredBox(color: scheme.surfaceContainer)
                    : Image.asset(
                        vehicle.imagen,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            ColoredBox(color: scheme.surfaceContainer),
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
                    style: text.titleMedium?.copyWith(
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
                  const SizedBox(height: 4),
                  Text(
                    tr(context, '${_money(_rateCents)} /día'),
                    style: text.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _amountCard(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final pendingColor = Theme.of(context).brightness == Brightness.dark
        ? AppTheme.amber
        : AppTheme.pendingFg;
    Widget row(String label, String value, {bool pending = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(tr(context, label), style: text.bodyMedium)),
          Text(
            tr(context, value),
            style: text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: pending ? pendingColor : null,
            ),
          ),
        ],
      ),
    );
    final base = vehicle.isPublishedListing;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr(context, 'Importe estimado'),
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            row(
              'Tarifa · ${_money(_rateCents)} × $_days día(s)',
              _money(_rateCents * _days),
            ),
            row(
              'Seguro',
              base ? 'Por confirmar' : _money(_pricing.insuranceCents),
              pending: base,
            ),
            row(
              'Tasa de servicio',
              base ? 'Por confirmar' : _money(_pricing.serviceFeeCents),
              pending: base,
            ),
            Divider(height: 20, color: scheme.outlineVariant),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    tr(context, 'Total estimado'),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  _money(_totalCents),
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                context,
                'La app no realiza cobros. Pagas a la empresa cuando confirme tu solicitud.',
              ),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context, List<_Step> pending, bool consents) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ready = pending.isEmpty && consents;
    final label = _sending
        ? 'Enviando…'
        : pending.isNotEmpty
        ? 'Completar: ${pending.first.label}'
        : !consents
        ? 'Acepta las condiciones'
        : 'Enviar solicitud';
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _money(_totalCents),
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  tr(context, '$_days día(s)'),
                  style: text.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton(
                key: const ValueKey('checkout-submit'),
                onPressed: _sending
                    ? null
                    : ready
                    ? _send
                    : pending.isNotEmpty
                    ? () => _resolve(pending.first)
                    : null,
                child: Text(tr(context, label)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Step {
  dates('Fechas'),
  pickup('Recojo'),
  driver('Conductor'),
  payment('Pago');

  const _Step(this.label);
  final String label;
}

/// Tarjeta de un paso: número (o ✓ al completarlo), título y acción.
class _StepCard extends StatelessWidget {
  const _StepCard({
    super.key,
    required this.number,
    required this.title,
    required this.done,
    required this.child,
    required this.actionLabel,
    required this.onAction,
    this.actionKey,
  });
  final int number;
  final String title, actionLabel;
  final bool done;
  final Widget child;
  final VoidCallback onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final doneColor = dark ? AppTheme.darkText : AppTheme.ink;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: BorderSide(
          color: done ? scheme.outlineVariant : AppTheme.amber,
          width: done ? 1 : 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? doneColor : Colors.transparent,
                    border: done
                        ? null
                        : Border.all(color: AppTheme.amber, width: 2.5),
                  ),
                  alignment: Alignment.center,
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: scheme.surface,
                        )
                      : Text(
                          '$number',
                          style: text.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      tr(context, title),
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  key: actionKey,
                  onPressed: onAction,
                  child: Text(tr(context, actionLabel)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 40, right: 8, top: 4),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila informativa de un paso, opcionalmente tocable.
class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.note,
    this.muted = false,
    this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final String? note;
  final bool muted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: scheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(context, title),
                style: text.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: muted ? scheme.onSurfaceVariant : null,
                ),
              ),
              Text(
                tr(context, subtitle),
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    tr(context, note!),
                    style: text.bodySmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.amber
                          : AppTheme.pendingFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (onTap != null)
          Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
      ],
    );
    return onTap == null
        ? content
        : InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: content,
          );
  }
}

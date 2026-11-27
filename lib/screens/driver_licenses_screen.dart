import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../models/driver_license.dart';
import '../services/app_analytics.dart';
import '../widgets/analytics_screen.dart';
import '../services/profile_validators.dart';
import '../state/app_controller.dart';
import '../widgets/profile_support_widgets.dart';

String licenseDate(DateTime? value) => value == null
    ? 'Sin completar'
    : '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

IconData licenseIcon(LicenseVehicle vehicle) => switch (vehicle) {
  LicenseVehicle.car => Icons.directions_car_outlined,
  LicenseVehicle.motorcycle => Icons.two_wheeler,
  LicenseVehicle.mototaxi => Icons.electric_rickshaw_outlined,
};

String licenseStatus(DriverLicense license) {
  if (license.validationError() != null) return 'Datos incompletos';
  return switch (LicenseValidity.status(license.expiresAt)) {
    LicenseStatus.missing => 'Datos incompletos',
    LicenseStatus.expired => 'Vencida',
    LicenseStatus.expiringSoon => 'Vence pronto',
    LicenseStatus.valid => 'Vigente según fechas',
  };
}

class DriverLicensesScreen extends StatelessWidget {
  const DriverLicensesScreen({super.key, required this.controller});
  final AppController controller;

  Future<void> _edit(
    BuildContext context,
    LicenseVehicle vehicle, [
    DriverLicense? license,
  ]) => Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => DriverLicenseEditor(
        controller: controller,
        vehicle: vehicle,
        license: license,
      ),
    ),
  );

  Future<void> _delete(BuildContext context, DriverLicense license) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Eliminar licencia')),
        content: Text(
          tr(
            context,
            '¿Eliminar ${license.category} · ${license.maskedNumber}? Las solicitudes anteriores conservarán los datos registrados.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'Cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr(context, 'Eliminar')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await controller.deleteLicense(license.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(tr(context, '$error'))));
      }
    }
  }

  Widget _license(
    BuildContext context,
    DriverLicense license,
    LicenseVehicle vehicle,
  ) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          tr(
            context,
            '${license.category.isEmpty ? 'Por completar' : license.category} · ${license.maskedNumber}',
          ),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          tr(
            context,
            license.issuer.isEmpty
                ? 'Completa la entidad emisora'
                : license.issuer,
          ),
        ),
        Text(tr(context, 'Vence: ${licenseDate(license.expiresAt)}')),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Chip(
              avatar: const Icon(Icons.event_outlined, size: 16),
              label: Text(tr(context, licenseStatus(license))),
            ),
            Chip(
              avatar: Icon(Icons.schedule, size: 16),
              label: Text(tr(context, 'Pendiente de revisión')),
            ),
          ],
        ),
        if (license.category == 'B-IIc')
          Text(
            tr(context, 'Este mismo documento aparece en Moto y Mototaxi.'),
            style: TextStyle(fontSize: 12),
          ),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () => _edit(context, vehicle, license),
              icon: const Icon(Icons.edit_outlined),
              label: Text(tr(context, 'Editar')),
            ),
            TextButton.icon(
              onPressed: () => _delete(context, license),
              icon: const Icon(Icons.delete_outline),
              label: Text(tr(context, 'Eliminar')),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => AnalyticsScreen(
    analytics: controller.analytics,
    screen: AppScreen.licenses,
    child: Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Mis licencias'))),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Text(
              tr(context, 'Una licencia para cada camino'),
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                context,
                'Registra los datos tal como aparecen en tu documento. La empresa debe revisarlo antes del recojo.',
              ),
            ),
            const SizedBox(height: 16),
            for (final vehicle in LicenseVehicle.values)
              FadeSlideIn(
                index: vehicle.index,
                child: Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(child: Icon(licenseIcon(vehicle))),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(context, vehicle.label),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    tr(
                                      context,
                                      vehicle == LicenseVehicle.car
                                          ? 'Clase A · uso particular'
                                          : vehicle.categories.join(' / '),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        for (final license in controller.licencias.where(
                          (l) => l.covers(vehicle),
                        ))
                          _license(context, license, vehicle),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => _edit(context, vehicle),
                          icon: const Icon(Icons.add),
                          label: Text(
                            tr(
                              context,
                              'Agregar licencia de ${vehicle.label.toLowerCase()}',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (controller.licencias.any(
              (l) => !LicenseVehicle.values.any(l.covers),
            ))
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(context, 'Registros anteriores por completar'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      for (final license in controller.licencias.where(
                        (l) => !LicenseVehicle.values.any(l.covers),
                      ))
                        _license(
                          context,
                          license,
                          license.category.startsWith('B')
                              ? LicenseVehicle.motorcycle
                              : LicenseVehicle.car,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class DriverLicenseEditor extends StatefulWidget {
  const DriverLicenseEditor({
    super.key,
    required this.controller,
    required this.vehicle,
    this.license,
  });
  final AppController controller;
  final LicenseVehicle vehicle;
  final DriverLicense? license;
  @override
  State<DriverLicenseEditor> createState() => _DriverLicenseEditorState();
}

class _DriverLicenseEditorState extends State<DriverLicenseEditor> {
  final _form = GlobalKey<FormState>();
  late final _number = TextEditingController(
    text: widget.license?.number ?? '',
  );
  late final _issuer = TextEditingController(
    text: widget.license?.issuer ?? '',
  );
  late final _restrictions = TextEditingController(
    text: widget.license?.restrictions ?? '',
  );
  late DateTime? _issued = widget.license?.issuedAt;
  late DateTime? _expires = widget.license?.expiresAt;
  late String? _category =
      widget.vehicle.categories.contains(widget.license?.category)
      ? widget.license?.category
      : widget.license == null
      ? widget.vehicle.categories.first
      : null;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    _issuer.dispose();
    _restrictions.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool issued) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(1900),
        last = issued ? today : DateTime(2100, 12, 31);
    var initial = (issued ? _issued : _expires) ?? today;
    initial = DateTime(initial.year, initial.month, initial.day);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final selected = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate: initial,
      helpText: tr(
        context,
        issued ? 'Fecha de emisión' : 'Fecha de vencimiento',
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        if (issued) {
          _issued = DriverLicense.date(selected);
        } else {
          _expires = DriverLicense.date(selected);
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final license = DriverLicense(
      id: widget.license?.id ?? '',
      number: _number.text,
      category: _category ?? '',
      issuer: _issuer.text,
      issuedAt: _issued,
      expiresAt: _expires,
      restrictions: _restrictions.text,
    );
    final error = license.validationError();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.saveLicense(license);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnalyticsScreen(
    analytics: widget.controller.analytics,
    screen: AppScreen.licenseEditor,
    child: PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr(
              context,
              '${widget.license == null ? 'Agregar' : 'Editar'} licencia de ${widget.vehicle.label.toLowerCase()}',
            ),
          ),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                tr(context, 'Datos de tu licencia'),
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  context,
                  'El registro queda pendiente de revisión por la empresa.',
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const ValueKey('license-number'),
                controller: _number,
                enabled: !_saving,
                textCapitalization: TextCapitalization.characters,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: tr(context, 'Número de licencia'),
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (value) => trNullable(
                  context,
                  (value?.trim().length ?? 0) < 4
                      ? 'Escribe al menos 4 caracteres.'
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const ValueKey('license-category'),
                initialValue: _category,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: tr(context, 'Clase y categoría'),
                ),
                items: [
                  for (final category in widget.vehicle.categories)
                    DropdownMenuItem(
                      value: category,
                      child: Text(tr(context, category)),
                    ),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _category = value),
                validator: (value) => trNullable(
                  context,
                  value == null
                      ? 'Selecciona la categoría de tu documento.'
                      : null,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                key: const ValueKey('license-issuer'),
                controller: _issuer,
                enabled: !_saving,
                maxLength: 160,
                decoration: InputDecoration(
                  labelText: tr(
                    context,
                    widget.vehicle == LicenseVehicle.car
                        ? 'Entidad emisora'
                        : 'Municipalidad provincial emisora',
                  ),
                  helperText: tr(context, 'Tal como figura en tu documento'),
                  prefixIcon: const Icon(Icons.account_balance_outlined),
                ),
                validator: (value) => trNullable(
                  context,
                  (value?.trim().length ?? 0) < 2
                      ? 'Completa la entidad emisora.'
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                key: const ValueKey('license-issued'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_available_outlined),
                title: Text(tr(context, 'Fecha de emisión')),
                subtitle: Text(tr(context, licenseDate(_issued))),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _saving ? null : () => _pickDate(true),
              ),
              ListTile(
                key: const ValueKey('license-expires'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(tr(context, 'Fecha de vencimiento')),
                subtitle: Text(tr(context, licenseDate(_expires))),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _saving ? null : () => _pickDate(false),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('license-restrictions'),
                controller: _restrictions,
                enabled: !_saving,
                maxLength: 500,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: tr(context, 'Restricciones (opcional)'),
                  hintText: tr(context, 'Por ejemplo: uso de lentes'),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    tr(context, _error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  tr(context, _saving ? 'Guardando…' : 'Guardar licencia'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LicenseChoice {
  const _LicenseChoice({this.license, this.manage = false});
  final DriverLicense? license;
  final bool manage;
}

Future<DriverLicense?> showBookingLicensePicker(
  BuildContext context, {
  required AppController controller,
  required String vehicleKind,
  required DateTime start,
  required DateTime end,
}) async {
  final vehicle = LicenseVehicle.fromKind(vehicleKind);
  if (vehicle == null) return null;
  while (context.mounted) {
    try {
      await controller.refreshLicenses();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                context,
                'No se pudieron cargar las licencias. Inténtalo de nuevo.',
              ),
            ),
          ),
        );
      }
      return null;
    }
    if (!context.mounted) return null;
    final matching = controller.licencias
        .where((license) => license.covers(vehicle))
        .toList();
    // Reuse a compatible document without adding another step to checkout.
    final valid =
        matching
            .where((license) => license.validFor(vehicle, start, end))
            .toList()
          ..sort((a, b) {
            final expiry = b.expiresAt!.compareTo(a.expiresAt!);
            return expiry != 0 ? expiry : a.id.compareTo(b.id);
          });
    if (valid.isNotEmpty) return valid.first;
    final result = await showModalBottomSheet<_LicenseChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .75,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'Licencia para ${vehicle.label.toLowerCase()}'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    context,
                    'Debe estar vigente del ${licenseDate(start)} al ${licenseDate(end)}. Categoría: ${vehicle.categories.join(' / ')}.',
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: matching.isEmpty
                      ? Center(
                          child: Text(
                            tr(
                              context,
                              'Agrega una licencia compatible para continuar.',
                            ),
                          ),
                        )
                      : ListView(
                          children: [
                            for (final license in matching)
                              ListTile(
                                enabled: license.validFor(vehicle, start, end),
                                leading: Icon(licenseIcon(vehicle)),
                                title: Text(
                                  tr(
                                    context,
                                    '${license.category} · ${license.maskedNumber}',
                                  ),
                                ),
                                subtitle: Text(
                                  tr(
                                    context,
                                    license.validFor(vehicle, start, end)
                                        ? 'Vence ${licenseDate(license.expiresAt)} · Pendiente de revisión'
                                        : license.validationError() ?? 'No cubre todas las fechas del alquiler.',
                                  ),
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: license.validFor(vehicle, start, end)
                                    ? () => Navigator.pop(
                                        context,
                                        _LicenseChoice(license: license),
                                      )
                                    : null,
                              ),
                          ],
                        ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(
                      context,
                      const _LicenseChoice(manage: true),
                    ),
                    icon: const Icon(Icons.add_card),
                    label: Text(
                      tr(
                        context,
                        'Agregar licencia de ${vehicle.label.toLowerCase()}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null) return null;
    if (!result.manage) return result.license;
    if (!context.mounted) return null;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DriverLicenseEditor(controller: controller, vehicle: vehicle),
      ),
    );
  }
  return null;
}

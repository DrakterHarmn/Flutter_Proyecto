import '../l10n/app_strings.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

import '../models/catalog_company.dart';
import '../models/rental_company.dart';
import '../state/app_controller.dart';

class CompanyCatalogScreen extends StatefulWidget {
  const CompanyCatalogScreen({
    super.key,
    required this.controller,
    this.latitude = -12.121,
    this.longitude = -77.03,
    this.selectKind,
    this.requiredBranchId,
  });
  final AppController controller;
  final double latitude, longitude;
  final String? selectKind;
  final String? requiredBranchId;
  @override
  State<CompanyCatalogScreen> createState() => _CompanyCatalogScreenState();
}

class _CompanyCatalogScreenState extends State<CompanyCatalogScreen> {
  final _query = TextEditingController();
  String? _error;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    try {
      await widget.controller.refreshCompanyCatalog();
      if (mounted && _error != null) setState(() => _error = null);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo leer el catálogo. Vuelve a intentarlo.',
        );
      }
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _edit([CatalogCompany? company]) async {
    await Navigator.push<CatalogCompany>(
      context,
      MaterialPageRoute(
        builder: (_) => CatalogCompanyEditor(
          controller: widget.controller,
          company: company,
          latitude: widget.latitude,
          longitude: widget.longitude,
          initialKind: widget.selectKind ?? 'car',
        ),
      ),
    );
  }

  Future<void> _delete(CatalogCompany company) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Eliminar empresa')),
        content: Text(
          tr(
            context,
            '¿Eliminar ${company.name} del catálogo? Los comprobantes anteriores conservarán sus datos.',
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
    if (accepted != true) return;
    try {
      await widget.controller.deleteCatalogCompany(company.id);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo eliminar la empresa.');
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final query = _query.text.trim().toLowerCase();
      final companies = widget.controller.companyCatalog
          .where(
            (c) =>
                (widget.requiredBranchId == null ||
                    c.id == widget.requiredBranchId) &&
                (widget.selectKind == null ||
                    c.kinds.contains(widget.selectKind)) &&
                '${c.name} ${c.address}'.toLowerCase().contains(query),
          )
          .toList();
      return Scaffold(
        appBar: AppBar(title: Text(tr(context, 'Mi catálogo de empresas'))),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _edit(),
          icon: const Icon(Icons.add_business_outlined),
          label: Text(tr(context, 'Registrar empresa')),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    tr(
                      context,
                      'Locales guardados en este dispositivo para tu cuenta. Confirma el servicio de alquiler directamente con la empresa.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _query,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: tr(context, 'Buscar por nombre o dirección'),
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null)
              ListTile(
                title: Text(tr(context, _error!)),
                trailing: TextButton(
                  onPressed: _reload,
                  child: Text(tr(context, 'Reintentar')),
                ),
              ),
            Expanded(
              child: companies.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          tr(
                            context,
                            'No hay empresas para mostrar. Registra un local real para comenzar.',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: companies.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final company = companies[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(context, company.displayName),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(company.address),
                                Text(tr(context, company.vehicleLabel)),
                                if (company.branchName != null)
                                  Text(tr(context, company.branchName!)),
                                if (company.coordinateNote != null)
                                  Text(tr(context, company.coordinateNote!)),
                                if (company.phone.isNotEmpty)
                                  Text(
                                    tr(context, 'Contacto: ${company.phone}'),
                                  ),
                                Text(
                                  tr(
                                    context,
                                    '${company.latitude.toStringAsFixed(5)}, ${company.longitude.toStringAsFixed(5)}',
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    if (!company.isPublishedBranch)
                                      TextButton.icon(
                                        onPressed: () => _edit(company),
                                        icon: const Icon(Icons.edit_outlined),
                                        label: Text(tr(context, 'Editar')),
                                      ),
                                    if (!company.isPublishedBranch)
                                      TextButton.icon(
                                        onPressed: () => _delete(company),
                                        icon: const Icon(Icons.delete_outline),
                                        label: Text(tr(context, 'Eliminar')),
                                      ),
                                    if (company.sourceUrl != null)
                                      TextButton(
                                        onPressed: () => launchUrl(
                                          Uri.parse(company.sourceUrl!),
                                        ),
                                        child: Text(tr(context, 'Ver fuente')),
                                      ),
                                    if (widget.selectKind != null)
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop<RentalCompany>(
                                              context,
                                              company.asPickup(
                                                widget.selectKind!,
                                                fromLatitude: widget.latitude,
                                                fromLongitude: widget.longitude,
                                              ),
                                            ),
                                        child: Text(
                                          tr(context, 'Usar esta empresa'),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    },
  );
}

class CatalogCompanyEditor extends StatefulWidget {
  const CatalogCompanyEditor({
    super.key,
    required this.controller,
    this.company,
    required this.latitude,
    required this.longitude,
    this.initialKind = 'car',
  });
  final AppController controller;
  final CatalogCompany? company;
  final double latitude, longitude;
  final String initialKind;
  @override
  State<CatalogCompanyEditor> createState() => _CatalogCompanyEditorState();
}

class _CatalogCompanyEditorState extends State<CatalogCompanyEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.company?.name ?? '');
  late final _address = TextEditingController(
    text: widget.company?.address ?? '',
  );
  late final _phone = TextEditingController(text: widget.company?.phone ?? '');
  late final _lat = TextEditingController(
    text: (widget.company?.latitude ?? widget.latitude).toStringAsFixed(6),
  );
  late final _lng = TextEditingController(
    text: (widget.company?.longitude ?? widget.longitude).toStringAsFixed(6),
  );
  late final Set<String> _kinds = {
    ...widget.company?.kinds ?? {widget.initialKind},
  };
  bool _confirmed = false, _saving = false;
  String? _error;
  double? _number(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
  @override
  void dispose() {
    for (final c in [_name, _address, _phone, _lat, _lng]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final company = CatalogCompany(
      id: widget.company?.id ?? '',
      name: _name.text,
      address: _address.text,
      latitude: _number(_lat.text) ?? double.nan,
      longitude: _number(_lng.text) ?? double.nan,
      kinds: _kinds,
      phone: _phone.text,
    );
    final error = company.validationError();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.controller.saveCatalogCompany(company);
      if (mounted) Navigator.pop(context, saved);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is StateError
              ? e.message.toString()
              : 'No se pudo guardar la empresa. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          tr(
            context,
            widget.company == null ? 'Registrar empresa' : 'Editar empresa',
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr(
                context,
                'Registra un negocio real que conozcas. Sus datos no son verificados por OpenStreetMap.',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('catalog-name'),
              controller: _name,
              enabled: !_saving,
              maxLength: 120,
              decoration: InputDecoration(
                labelText: tr(context, 'Nombre de la empresa'),
              ),
              validator: (v) => trNullable(
                context,
                (v?.trim().length ?? 0) < 3
                    ? 'Escribe el nombre real de la empresa.'
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('catalog-address'),
              controller: _address,
              enabled: !_saving,
              maxLength: 240,
              decoration: InputDecoration(
                labelText: tr(context, 'Dirección del local'),
              ),
              validator: (v) => trNullable(
                context,
                (v?.trim().length ?? 0) < 6 ? 'Completa la dirección.' : null,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              enabled: !_saving,
              maxLength: 24,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr(context, 'Teléfono (opcional)'),
              ),
            ),
            const SizedBox(height: 12),
            Text(tr(context, 'Vehículos que alquila')),
            Wrap(
              spacing: 8,
              children: [
                for (final kind in ['car', 'motorcycle'])
                  FilterChip(
                    label: Text(tr(context, kind == 'car' ? 'Autos' : 'Motos')),
                    selected: _kinds.contains(kind),
                    onSelected: _saving
                        ? null
                        : (selected) => setState(() {
                            if (selected) {
                              _kinds.add(kind);
                            } else {
                              _kinds.remove(kind);
                            }
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              tr(
                context,
                'Se propone el punto seleccionado en el mapa. Comprueba que corresponda a la entrada del local.',
              ),
            ),
            const SizedBox(height: 12),
            for (final field in [
              (_lat, 'Latitud', 90.0, 'catalog-lat'),
              (_lng, 'Longitud', 180.0, 'catalog-lng'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  key: ValueKey(field.$4),
                  controller: field.$1,
                  enabled: !_saving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(labelText: tr(context, field.$2)),
                  validator: (v) {
                    final n = _number(v ?? '');
                    return n == null || !n.isFinite || n.abs() > field.$3
                        ? 'Coordenada inválida.'
                        : null;
                  },
                ),
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _confirmed,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _confirmed = v ?? false),
              title: Text(
                tr(
                  context,
                  'He confirmado la ubicación y el servicio de alquiler con la empresa. Esto no confirma una reserva.',
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  tr(context, _error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('catalog-save'),
              onPressed: !_confirmed || _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                tr(context, _saving ? 'Guardando…' : 'Guardar empresa'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

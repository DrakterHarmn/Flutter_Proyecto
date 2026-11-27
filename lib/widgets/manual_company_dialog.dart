import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../models/rental_company.dart';

/// A local pickup point supplied by the customer, not a search result.
class ManualCompanyDialog extends StatefulWidget {
  const ManualCompanyDialog({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.kind,
  });
  final double latitude, longitude;
  final String kind;
  @override
  State<ManualCompanyDialog> createState() => _ManualCompanyDialogState();
}

class _ManualCompanyDialogState extends State<ManualCompanyDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _address = TextEditingController();
  late final _latitude = TextEditingController(
    text: widget.latitude.toStringAsFixed(6),
  );
  late final _longitude = TextEditingController(
    text: widget.longitude.toStringAsFixed(6),
  );
  bool _confirmed = false;

  double? _number(String? value) =>
      double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  String? _coordinate(String? value, double limit) {
    final number = _number(value);
    return number == null || !number.isFinite || number.abs() > limit
        ? 'Coordenada inválida'
        : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(tr(context, 'Ingresar empresa de recojo')),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  context,
                  'Usa esta opción si ya conoces el negocio. Los datos son declarados por ti y no se verifican en OpenStreetMap.',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('manual-company-name'),
                controller: _name,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: tr(context, 'Nombre de la empresa'),
                ),
                validator: (value) => trNullable(
                  context,
                  (value?.trim().length ?? 0) < 3
                      ? 'Escribe el nombre real de la empresa'
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('manual-company-address'),
                controller: _address,
                maxLength: 240,
                decoration: InputDecoration(
                  labelText: tr(context, 'Dirección del local'),
                ),
                validator: (value) => trNullable(
                  context,
                  (value?.trim().length ?? 0) < 6
                      ? 'Escribe la dirección del local'
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  context,
                  'Comprueba las coordenadas del local. Se propone el punto seleccionado en el mapa.',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('manual-company-latitude'),
                controller: _latitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(labelText: tr(context, 'Latitud')),
                validator: (value) =>
                    trNullable(context, _coordinate(value, 90)),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('manual-company-longitude'),
                controller: _longitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(labelText: tr(context, 'Longitud')),
                validator: (value) =>
                    trNullable(context, _coordinate(value, 180)),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _confirmed,
                onChanged: (value) =>
                    setState(() => _confirmed = value ?? false),
                title: Text(
                  tr(
                    context,
                    'He confirmado el local y su ubicación con la empresa. Registrar estos datos no confirma la reserva.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tr(context, 'Cancelar')),
      ),
      FilledButton(
        key: const ValueKey('manual-company-confirm'),
        onPressed: !_confirmed
            ? null
            : () {
                if (!_form.currentState!.validate()) return;
                Navigator.pop(
                  context,
                  RentalCompany(
                    id: 'manual:${DateTime.now().microsecondsSinceEpoch}',
                    name: _name.text.trim(),
                    address: _address.text.trim(),
                    latitude: _number(_latitude.text)!,
                    longitude: _number(_longitude.text)!,
                    // The point itself is chosen as pickup; it is not ranked as a search hit.
                    distanceMeters: 0,
                    primaryType: 'manual_${widget.kind}_rental',
                  ),
                );
              },
        child: Text(tr(context, 'Usar esta empresa')),
      ),
    ],
  );
}

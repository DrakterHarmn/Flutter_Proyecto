import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/payment_method.dart';
import '../models/registered_payment.dart';
import '../state/app_controller.dart';

class PaymentAccountsScreen extends StatelessWidget {
  const PaymentAccountsScreen({
    super.key,
    required this.controller,
    this.forBooking = false,
  });
  final bool forBooking;
  final AppController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Mis métodos de pago'))),
      bottomNavigationBar: !forBooking
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: controller.availablePayments.isEmpty
                      ? null
                      : () => Navigator.pop(context),
                  child: Text(tr(context, 'Continuar con la reserva')),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            tr(context, 'Tus formas de pago'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              context,
              'Registra los métodos que usarás para coordinar tus alquileres. Al reservar solo aparecerán los registrados y vigentes.',
            ),
          ),
          const SizedBox(height: 18),
          for (final method in PaymentMethod.values) _card(context, method),
          const SizedBox(height: 12),
          Text(
            tr(
              context,
              'La tarjeta se registra como referencia con sus últimos cuatro dígitos. No queda habilitada para cobros automáticos. Las billeteras son declaradas por ti; la app no verifica su titularidad.',
            ),
          ),
        ],
      ),
    ),
  );

  Widget _card(BuildContext context, PaymentMethod method) {
    RegisteredPayment? saved;
    for (final item in controller.registeredPayments) {
      if (item.method == method) saved = item;
    }
    final account = saved;
    final invalid = account?.validationError();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    method == PaymentMethod.visa
                        ? Icons.credit_card
                        : method == PaymentMethod.cash
                        ? Icons.payments_outlined
                        : Icons.phone_android,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr(context, method.label),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Chip(
                    label: Text(
                      tr(
                        context,
                        account == null
                            ? 'Sin registrar'
                            : invalid != null
                            ? 'Revisar'
                            : 'Registrado',
                      ),
                    ),
                  ),
                ],
              ),
              if (account != null) ...[
                const SizedBox(height: 10),
                Text(account.description),
                if (account.method == PaymentMethod.visa)
                  Text(tr(context, 'Titular: ${account.holder}')),
                if (invalid != null)
                  Text(
                    tr(context, invalid),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (controller.metodoPagoPreferido == method)
                  Text(tr(context, 'Método preferido')),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    key: ValueKey('register-${method.id}'),
                    icon: Icon(
                      account == null ? Icons.add : Icons.edit_outlined,
                    ),
                    label: Text(
                      tr(
                        context,
                        account == null
                            ? 'Registrar ${method.label}'
                            : 'Editar',
                      ),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _PaymentEditor(
                          controller: controller,
                          method: method,
                          initial: account,
                        ),
                      ),
                    ),
                  ),
                  if (account != null &&
                      invalid == null &&
                      controller.metodoPagoPreferido != method)
                    TextButton(
                      onPressed: () => _act(
                        context,
                        () => controller.changePreferredPayment(method),
                      ),
                      child: Text(tr(context, 'Preferido')),
                    ),
                  if (account != null)
                    TextButton(
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(tr(context, 'Eliminar método')),
                            content: Text(
                              tr(
                                context,
                                'Las solicitudes anteriores conservarán la referencia registrada. El método dejará de ofrecerse para nuevas reservas.',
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
                        if (ok == true && context.mounted) {
                          await _act(
                            context,
                            () => controller.deleteRegisteredPayment(method),
                          );
                        }
                      },
                      child: Text(tr(context, 'Eliminar')),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _act(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                context,
                'No se pudo guardar el cambio. Inténtalo nuevamente.',
              ),
            ),
          ),
        );
      }
    }
  }
}

class _PaymentEditor extends StatefulWidget {
  const _PaymentEditor({
    required this.controller,
    required this.method,
    this.initial,
  });
  final AppController controller;
  final PaymentMethod method;
  final RegisteredPayment? initial;
  @override
  State<_PaymentEditor> createState() => _PaymentEditorState();
}

class _PaymentEditorState extends State<_PaymentEditor> {
  final _form = GlobalKey<FormState>();
  late final _holder = TextEditingController(
    text: widget.initial?.holder ?? '',
  );
  late final _last4 = TextEditingController(text: widget.initial?.last4 ?? '');
  late final _month = TextEditingController(
    text: widget.initial?.expiryMonth?.toString() ?? '',
  );
  late final _year = TextEditingController(
    text: widget.initial?.expiryYear?.toString() ?? '',
  );
  late final _phone = TextEditingController(text: widget.initial?.phone ?? '');
  bool _saving = false, _declared = false;
  String? _error;
  @override
  void dispose() {
    for (final c in [_holder, _last4, _month, _year, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(
    String key,
    String label,
    TextEditingController c, {
    int? digits,
    int max = 100,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      key: ValueKey(key),
      controller: c,
      enabled: !_saving,
      maxLength: digits ?? max,
      keyboardType: digits != null ? TextInputType.number : TextInputType.name,
      inputFormatters: digits != null
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: InputDecoration(labelText: tr(context, label)),
      validator: (value) => trNullable(
        context,
        (value?.trim().isEmpty ?? true) ? 'Completa este campo' : null,
      ),
    ),
  );

  Future<void> _save() async {
    if (_saving || !_declared || !_form.currentState!.validate()) return;
    final method = widget.method;
    final account = RegisteredPayment(
      method: method,
      holder: method == PaymentMethod.visa ? _holder.text.trim() : '',
      last4: method == PaymentMethod.visa ? _last4.text : '',
      expiryMonth: method == PaymentMethod.visa
          ? int.tryParse(_month.text)
          : null,
      expiryYear: method == PaymentMethod.visa
          ? int.tryParse(_year.text)
          : null,
      phone: method == PaymentMethod.yape || method == PaymentMethod.plin
          ? _phone.text
          : '',
    );
    final error = account.validationError();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.saveRegisteredPayment(account);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo guardar. Vuelve a intentarlo.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tr(context, 'Registrar ${widget.method.label}')),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (widget.method == PaymentMethod.visa) ...[
            Text(
              tr(
                context,
                'Guarda una referencia de tu Visa. Introduce solo los últimos cuatro dígitos, nunca el número completo ni el CVV.',
              ),
            ),
            const SizedBox(height: 18),
            _field('payment-holder', 'Nombre del titular', _holder),
            _field('payment-last4', 'Últimos 4 dígitos', _last4, digits: 4),
            _field(
              'payment-expiry-month',
              'Mes de vencimiento (MM)',
              _month,
              digits: 2,
            ),
            _field(
              'payment-expiry-year',
              'Año de vencimiento (AAAA)',
              _year,
              digits: 4,
            ),
          ] else if (widget.method == PaymentMethod.cash)
            Text(
              tr(
                context,
                'Habilita efectivo para coordinar el pago al recoger el vehículo. No requiere datos bancarios.',
              ),
            )
          else ...[
            Text(
              tr(
                context,
                'Registra tu celular asociado a ${widget.method.label}. No se solicitan claves ni códigos de aprobación.',
              ),
            ),
            const SizedBox(height: 18),
            _field('payment-phone', 'Celular asociado', _phone, digits: 9),
          ],
          CheckboxListTile(
            value: _declared,
            onChanged: _saving
                ? null
                : (value) => setState(() => _declared = value ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              tr(
                context,
                'Confirmo estos datos y autorizo guardarlos en mi perfil local para coordinar mis reservas.',
              ),
            ),
          ),
          if (_error != null)
            Text(
              tr(context, _error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('save-payment-account'),
            onPressed: _saving || !_declared ? null : _save,
            child: Text(tr(context, _saving ? 'Guardando…' : 'Guardar método')),
          ),
        ],
      ),
    ),
  );
}

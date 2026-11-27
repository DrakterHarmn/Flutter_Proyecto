import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../models/payment_method.dart';
import '../models/registered_payment.dart';

/// Snapshot of the same quote that the customer will review before saving.
class RentalPaymentSummary {
  const RentalPaymentSummary({
    required this.vehicleName,
    required this.companyName,
    required this.companyAddress,
    required this.start,
    required this.end,
    required this.days,
    required this.dailyRateCents,
    required this.insuranceCents,
    required this.serviceFeeCents,
    this.currency = 'PEN',
    this.baseOnly = false,
  });

  final String vehicleName, companyName, companyAddress, currency;
  final bool baseOnly;
  final DateTime start, end;
  final int days, dailyRateCents, insuranceCents, serviceFeeCents;
  int get totalCents =>
      dailyRateCents * days + insuranceCents + serviceFeeCents;
}

String _money(int cents, [String currency = 'PEN']) =>
    '${currency == 'USD' ? 'US\$' : 'S/'} ${(cents / 100).toStringAsFixed(2)}';
String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

IconData _icon(PaymentMethod method) => switch (method) {
  PaymentMethod.visa => Icons.credit_card_rounded,
  PaymentMethod.yape => Icons.phone_android_rounded,
  PaymentMethod.plin => Icons.swap_horiz_rounded,
  PaymentMethod.cash => Icons.payments_outlined,
};

Color _brand(PaymentMethod method) => switch (method) {
  PaymentMethod.visa => const Color(0xFF245DB5),
  PaymentMethod.yape => const Color(0xFF8535A2),
  PaymentMethod.plin => const Color(0xFF008C99),
  PaymentMethod.cash => const Color(0xFF3C8257),
};

String _subtitle(PaymentMethod method) => switch (method) {
  PaymentMethod.visa => 'Débito o crédito, con la empresa',
  PaymentMethod.yape => 'Número o QR oficial del negocio',
  PaymentMethod.plin => 'Desde la aplicación de tu banco',
  PaymentMethod.cash => 'En el local, al recoger el vehículo',
};

List<String> _instructions(PaymentMethod method) => switch (method) {
  PaymentMethod.visa => const [
    'Confirma con la empresa si acepta Visa y cómo realizar el pago.',
    'Paga en su terminal o en el enlace oficial que te proporcione.',
    'Solicita el comprobante de pago directamente a la empresa.',
  ],
  PaymentMethod.yape => const [
    'Solicita a la empresa su número o QR oficial.',
    'Verifica el nombre del destinatario y el importe en Yape antes de enviar.',
    'Coordina con la empresa la validación de la operación.',
  ],
  PaymentMethod.plin => const [
    'Solicita a la empresa su número o QR afiliado a Plin.',
    'Abre la aplicación de tu banco y comprueba destinatario e importe.',
    'Coordina con la empresa la validación de la operación.',
  ],
  PaymentMethod.cash => const [
    'Coordina la disponibilidad del vehículo y el importe con la empresa.',
    'Realiza el pago en el local de recojo seleccionado.',
    'Solicita el comprobante correspondiente al entregar el dinero.',
  ],
};

Future<PaymentMethod?> showPaymentMethodPicker(
  BuildContext context, {
  PaymentMethod? initial,
  RentalPaymentSummary? summary,
  List<RegisteredPayment> accounts = const [],
}) => showModalBottomSheet<PaymentMethod>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * .9,
    child: _PaymentFlow(initial: initial, summary: summary, accounts: accounts),
  ),
);

class _PaymentFlow extends StatefulWidget {
  const _PaymentFlow({this.initial, this.summary, this.accounts = const []});
  final List<RegisteredPayment> accounts;
  final PaymentMethod? initial;
  final RentalPaymentSummary? summary;
  @override
  State<_PaymentFlow> createState() => _PaymentFlowState();
}

class _PaymentFlowState extends State<_PaymentFlow> {
  late int _step = widget.summary == null ? 1 : 0;
  late PaymentMethod? _selected =
      widget.accounts.any(
        (a) => a.method == widget.initial && a.validationError() == null,
      )
      ? widget.initial
      : null;
  List<PaymentMethod> get _methodsAvailable => widget.accounts
      .where((a) => a.validationError() == null)
      .map((a) => a.method)
      .toList();
  String _accountDescription(PaymentMethod method) {
    for (final account in widget.accounts) {
      if (account.method == method) return account.description;
    }
    return _subtitle(method);
  }

  int get _firstStep => widget.summary == null ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labels = widget.summary == null
        ? const ['Método', 'Coordinación']
        : const ['Resumen', 'Método', 'Coordinación'];
    final summary = widget.summary;
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('payment-back'),
                  tooltip: tr(
                    context,
                    _step == _firstStep ? 'Cerrar' : 'Volver',
                  ),
                  onPressed: () => _step == _firstStep
                      ? Navigator.pop(context)
                      : setState(() => _step--),
                  icon: Icon(
                    _step == _firstStep ? Icons.close : Icons.arrow_back,
                  ),
                ),
                Expanded(
                  child: Text(
                    tr(context, switch (_step) {
                      0 => 'Resumen del alquiler',
                      1 => 'Método de pago',
                      _ => 'Coordinar el pago',
                    }),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= _step - _firstStep
                                ? scheme.primary
                                : scheme.outlineVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          tr(context, labels[i]),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(.04, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: SingleChildScrollView(
                key: ValueKey(_step),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: switch (_step) {
                  0 => _summary(summary!),
                  1 => _methods(),
                  _ => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PaymentCoordinationCard(
                        method: _selected!,
                        companyName: summary?.companyName,
                        totalCents: summary?.totalCents,
                        currency: summary?.currency ?? 'PEN',
                      ),
                      const SizedBox(height: 16),
                      _note(
                        summary == null
                            ? 'Guardarás una preferencia para tus próximas solicitudes. Puedes cambiarla antes de reservar.'
                            : 'Después revisarás y aceptarás las condiciones y el importe. Tu solicitud se guardará al confirmar ese resumen.',
                      ),
                    ],
                  ),
                },
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: ValueKey(_step == 2 ? 'payment-save' : 'payment-next'),
                onPressed: _step == 1 && _selected == null
                    ? null
                    : () {
                        if (_step < 2) {
                          setState(() => _step++);
                        } else {
                          Navigator.pop(context, _selected);
                        }
                      },
                icon: Icon(
                  _step == 2
                      ? Icons.check_circle_outline
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(
                  tr(
                    context,
                    _step == 0
                        ? 'Elegir método de pago'
                        : _step == 1
                        ? 'Continuar'
                        : summary == null
                        ? 'Guardar preferencia'
                        : 'Usar este método',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary(RentalPaymentSummary summary) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.directions_car_rounded,
              size: 44,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              tr(context, summary.vehicleName),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _line('Recojo', _date(summary.start)),
            _line('Devolución', _date(summary.end)),
            _line('Local', summary.companyName),
            if (summary.companyAddress.isNotEmpty)
              Text(tr(context, summary.companyAddress)),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _panel(
        Column(
          children: [
            _line(
              '${summary.days} día(s) × ${_money(summary.dailyRateCents, summary.currency)}',
              _money(summary.days * summary.dailyRateCents, summary.currency),
            ),
            _line(
              'Seguro',
              summary.baseOnly
                  ? 'Por confirmar'
                  : _money(summary.insuranceCents, summary.currency),
            ),
            _line(
              'Tasa de servicio',
              summary.baseOnly
                  ? 'Por confirmar'
                  : _money(summary.serviceFeeCents, summary.currency),
            ),
            const Divider(height: 24),
            _line(
              'Total estimado',
              _money(summary.totalCents, summary.currency),
              strong: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _note(
        'Importe referencial sujeto a confirmación de la empresa. No se realiza un cobro ni una retención de garantía desde esta app.',
      ),
    ],
  );

  Widget _methods() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        tr(
          context,
          widget.summary == null
              ? 'Elige tu forma de pago preferida.'
              : 'Elige cómo coordinarás ${_money(widget.summary!.totalCents, widget.summary!.currency)} con la empresa.',
        ),
      ),
      const SizedBox(height: 16),
      if (_methodsAvailable.isEmpty)
        Text(
          tr(
            context,
            'No tienes métodos vigentes registrados. Agrégalos desde Perfil → Métodos de pago.',
          ),
        ),
      for (final method in _methodsAvailable)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(
            selected: _selected == method,
            child: Material(
              color: _selected == method
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: _selected == method
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: _selected == method ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                key: ValueKey('payment-method-${method.id}'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                leading: _badge(method),
                title: Text(
                  tr(context, method.label),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(tr(context, _accountDescription(method))),
                trailing: Icon(
                  _selected == method
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                onTap: () => setState(() => _selected = method),
              ),
            ),
          ),
        ),
      _note(
        'La app registra tu elección. No solicita número de tarjeta, CVV, claves bancarias ni códigos de aprobación.',
      ),
    ],
  );

  Widget _panel(Widget child) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );

  Widget _line(String label, String value, {bool strong = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            tr(context, label),
            style: strong ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            tr(context, value),
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _note(String text) => _panel(
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            tr(context, text),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}

Widget _badge(PaymentMethod method) => Container(
  width: 42,
  height: 42,
  decoration: BoxDecoration(
    color: _brand(method).withValues(alpha: .12),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Icon(_icon(method), color: _brand(method)),
);

/// Instructions and an honest pending status; no simulated payment success.
class PaymentCoordinationCard extends StatelessWidget {
  const PaymentCoordinationCard({
    super.key,
    required this.method,
    this.companyName,
    this.totalCents,
    this.reference,
    this.cancelled = false,
    this.currency = 'PEN',
  });
  final PaymentMethod method;
  final String? companyName, reference;
  final int? totalCents;
  final bool cancelled;
  final String currency;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _badge(method),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tr(context, method.label),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Chip(
            avatar: Icon(
              cancelled ? Icons.cancel_outlined : Icons.schedule,
              size: 18,
            ),
            label: Text(
              tr(
                context,
                cancelled ? 'Solicitud cancelada' : 'Pago por coordinar',
              ),
            ),
          ),
          if (totalCents != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                tr(
                  context,
                  'Importe estimado: ${_money(totalCents!, currency)}',
                ),
              ),
            ),
          if (currency == 'USD')
            Text(
              tr(
                context,
                'Importe en dólares. Para pagar en soles por Yape o Plin, acuerda antes la conversión con la empresa.',
              ),
            ),
          if (companyName != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(tr(context, 'Local: $companyName')),
            ),
          if (reference != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SelectableText('Referencia de solicitud: $reference'),
            ),
          const SizedBox(height: 14),
          if (cancelled)
            Text(
              tr(
                context,
                'Esta solicitud está cancelada. Coordina cualquier consulta sobre pagos directamente con la empresa.',
              ),
            )
          else ...[
            for (final (index, text) in _instructions(method).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(context, '${index + 1}.'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(tr(context, text))),
                  ],
                ),
              ),
            Text(
              tr(
                context,
                'El pago y la disponibilidad deben confirmarse directamente con la empresa. La app no envía solicitudes de cobro ni verifica transferencias.',
              ),
              style: TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
    ),
  );
}

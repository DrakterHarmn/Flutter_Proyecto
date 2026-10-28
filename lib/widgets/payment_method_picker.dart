import 'package:flutter/material.dart';

import '../models/payment_method.dart';

Future<PaymentMethod?> showPaymentMethodPicker(
  BuildContext context, {
  PaymentMethod? initial,
}) => showModalBottomSheet<PaymentMethod>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Coordinar el pago',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Elige cómo pagarás a la empresa. La app registra tu elección; no realiza cobros ni solicita datos de tarjeta.',
            ),
            const SizedBox(height: 12),
            for (final method in PaymentMethod.values)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: Icon(switch (method) {
                  PaymentMethod.visa => Icons.credit_card,
                  PaymentMethod.yape => Icons.phone_android,
                  PaymentMethod.plin => Icons.swap_horiz,
                  PaymentMethod.cash => Icons.payments_outlined,
                }),
                title: Text(method.label),
                subtitle: Text(method.instructions),
                trailing: initial == method
                    ? const Icon(Icons.check_circle)
                    : const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(context, method),
              ),
          ],
        ),
      ),
    ),
  ),
);

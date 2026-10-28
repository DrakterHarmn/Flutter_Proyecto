import 'package:flutter/material.dart';

import '../models/reservation_approval.dart';

String approvalDate(DateTime value) {
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} ${two(local.hour)}:${two(local.minute)}';
}

/// Returns acceptance only after both declarations are explicitly checked.
class ReservationReviewDialog extends StatefulWidget {
  const ReservationReviewDialog({
    super.key,
    required this.summary,
    required this.totalCents,
  });
  final String summary;
  final int totalCents;
  @override
  State<ReservationReviewDialog> createState() =>
      _ReservationReviewDialogState();
}

class _ReservationReviewDialogState extends State<ReservationReviewDialog> {
  bool _requestAccepted = false, _amountAccepted = false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Revisa y acepta tu solicitud'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.summary),
            const Divider(height: 28),
            Text(
              'Tu aprobación',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _requestAccepted,
              onChanged: (value) =>
                  setState(() => _requestAccepted = value ?? false),
              title: const Text(ReservationApproval.requestTerms),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _amountAccepted,
              onChanged: (value) =>
                  setState(() => _amountAccepted = value ?? false),
              title: const Text(ReservationApproval.amountTerms),
            ),
            const SizedBox(height: 8),
            const Text(
              'Se guardará la fecha, el importe y la versión de las condiciones aceptadas. El comprobante no es una factura tributaria.',
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Volver'),
      ),
      FilledButton(
        onPressed: _requestAccepted && _amountAccepted
            ? () => Navigator.pop(
                context,
                ReservationApproval(
                  acceptedAt: DateTime.now().toUtc(),
                  totalCents: widget.totalCents,
                ),
              )
            : null,
        child: const Text('Aceptar y generar comprobante'),
      ),
    ],
  );
}

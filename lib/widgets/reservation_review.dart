import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../models/reservation_approval.dart';
import '../theme/app_theme.dart';

String approvalDate(DateTime value) {
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} ${two(local.hour)}:${two(local.minute)}';
}

/// Una fila del resumen: icono, etiqueta y valor.
typedef ReviewDetail = (IconData icon, String label, String value);

/// Pantalla completa "Revisa tu solicitud". Devuelve la aprobación solo
/// después de marcar explícitamente las dos declaraciones.
class ReservationReviewDialog extends StatefulWidget {
  const ReservationReviewDialog({
    super.key,
    required this.summary,
    required this.totalCents,
    this.title,
    this.subtitle,
    this.image,
    this.details = const [],
    this.amountLines = const [],
    this.totalLabel,
  });

  /// Texto completo de condiciones (se muestra al final como respaldo).
  final String summary;
  final int totalCents;
  final String? title, subtitle, image, totalLabel;
  final List<ReviewDetail> details;

  /// Conceptos del importe: (concepto, valor).
  final List<(String, String)> amountLines;
  @override
  State<ReservationReviewDialog> createState() =>
      _ReservationReviewDialogState();
}

class _ReservationReviewDialogState extends State<ReservationReviewDialog> {
  bool _requestAccepted = false, _amountAccepted = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ready = _requestAccepted && _amountAccepted;
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: tr(context, 'Volver'),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(tr(context, 'Revisa tu solicitud')),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.title != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            if (widget.image != null &&
                                widget.image!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    widget.image!,
                                    width: 88,
                                    height: 64,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const SizedBox(width: 88, height: 64),
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(context, widget.title!),
                                    style: text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (widget.subtitle != null)
                                    Text(
                                      tr(context, widget.subtitle!),
                                      style: text.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (widget.details.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < widget.details.length; i++) ...[
                            if (i > 0)
                              Divider(height: 1, color: scheme.outlineVariant),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(widget.details[i].$1, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tr(context, widget.details[i].$2),
                                          style: text.labelMedium?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          tr(context, widget.details[i].$3),
                                          style: text.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (widget.amountLines.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              tr(context, 'Importe estimado'),
                              style: text.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final line in widget.amountLines)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        tr(context, line.$1),
                                        style: text.bodyMedium,
                                      ),
                                    ),
                                    Text(
                                      tr(context, line.$2),
                                      style: text.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: line.$2 == 'Por confirmar'
                                            ? (Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? AppTheme.amber
                                                  : AppTheme.pendingFg)
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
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
                                  widget.totalLabel ??
                                      (widget.totalCents / 100).toStringAsFixed(
                                        2,
                                      ),
                                  style: text.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    tr(context, 'Tu aprobación'),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _requestAccepted,
                    onChanged: (value) =>
                        setState(() => _requestAccepted = value ?? false),
                    title: Text(
                      tr(context, ReservationApproval.requestTerms),
                      style: text.bodySmall?.copyWith(height: 1.4),
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _amountAccepted,
                    onChanged: (value) =>
                        setState(() => _amountAccepted = value ?? false),
                    title: Text(
                      tr(context, ReservationApproval.amountTerms),
                      style: text.bodySmall?.copyWith(height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: Text(
                      tr(context, 'Ver resumen completo'),
                      style: text.labelLarge,
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          tr(context, widget.summary),
                          style: text.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    tr(
                      context,
                      'Se guardará la fecha, el importe y la versión de las condiciones aceptadas. El comprobante no es una factura tributaria.',
                    ),
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: FilledButton(
              onPressed: ready
                  ? () => Navigator.pop(
                      context,
                      ReservationApproval(
                        acceptedAt: DateTime.now().toUtc(),
                        totalCents: widget.totalCents,
                      ),
                    )
                  : null,
              child: Text(tr(context, 'Enviar solicitud')),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pasos de la solicitud: hechos (marino), actual (anillo ámbar), pendientes.
class RequestTimeline extends StatelessWidget {
  const RequestTimeline({
    super.key,
    required this.steps,
    required this.current,
  });
  final List<(String, String?)> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = Theme.of(context).brightness == Brightness.dark
        ? AppTheme.darkText
        : AppTheme.ink;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
        child: Column(
          children: [
            for (var i = 0; i < steps.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < current ? done : scheme.surface,
                            border: i < current
                                ? null
                                : Border.all(
                                    color: i == current
                                        ? AppTheme.amber
                                        : scheme.outline,
                                    width: i == current ? 3 : 2,
                                  ),
                          ),
                          child: i < current
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: scheme.surface,
                                )
                              : null,
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: i < current ? done : scheme.outlineVariant,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(context, steps[i].$1),
                              style: text.bodyMedium?.copyWith(
                                fontWeight: i <= current
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: i <= current
                                    ? null
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                            if (steps[i].$2 != null)
                              Text(
                                steps[i].$2!,
                                style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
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
}

import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../models/vehiculo.dart';
import '../theme/app_theme.dart';

class VehiculoCard extends StatefulWidget {
  const VehiculoCard({
    super.key,
    required this.vehicle,
    required this.favorite,
    required this.onTap,
    required this.onFavorite,
    this.compact = false,
    this.days,
  });
  final Vehiculo vehicle;
  final bool favorite;

  /// Días elegidos en Inicio; con ellos la tarjeta muestra el total.
  final int? days;
  final bool compact;
  final VoidCallback onTap, onFavorite;
  @override
  State<VehiculoCard> createState() => _VehiculoCardState();
}

class _VehiculoCardState extends State<VehiculoCard> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final v = widget.vehicle, scheme = Theme.of(context).colorScheme;
    if (widget.compact) return _compact(context);
    final text = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final days = widget.days;
    final total = days == null ? null : v.rateForDays(days) * days;
    final specs = <(IconData, String)>[
      v.tipo == 'car'
          ? (
              Icons.people_outline,
              v.capacityConfirmed
                  ? '${v.asientos} plazas'
                  : 'Plazas por confirmar',
            )
          : (
              Icons.speed_outlined,
              v.cilindradaCc == null ? 'Moto' : '${v.cilindradaCc} cc',
            ),
      (Icons.settings_outlined, v.transmision),
      (Icons.local_gas_station_outlined, v.combustible),
    ];
    return AnimatedScale(
      scale: _pressed ? .985 : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 150),
      child: Card(
        margin: const EdgeInsets.only(bottom: 14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Hero(
                    tag: v.id,
                    child: AspectRatio(
                      aspectRatio: 2.1,
                      child: v.imagen.isEmpty
                          ? _fallback(context, v)
                          : Image.asset(
                              v.imagen,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _fallback(context, v),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (dark ? AppTheme.darkCanvas : Colors.white)
                            .withValues(alpha: .92),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        tr(context, v.categoria),
                        style: text.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton.filled(
                      tooltip: tr(
                        context,
                        widget.favorite
                            ? 'Quitar de favoritos'
                            : 'Agregar a favoritos',
                      ),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        backgroundColor:
                            (dark ? AppTheme.darkCanvas : Colors.white)
                                .withValues(alpha: .92),
                        foregroundColor: widget.favorite
                            ? AppTheme.favorite(context)
                            : scheme.onSurface,
                      ),
                      onPressed: widget.onFavorite,
                      icon: Icon(
                        widget.favorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(context, v.nombre),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (v.companyName != null)
                                Text(
                                  tr(
                                    context,
                                    '${v.companyName} · ${(v.branchName ?? '').split(' · recojo').first}',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text.rich(
                              TextSpan(
                                text:
                                    '${v.currencySymbol} ${v.rateForDays(days ?? 1).toStringAsFixed(0)}',
                                children: [
                                  TextSpan(
                                    text: tr(context, ' /día'),
                                    style: text.labelMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              total == null
                                  ? tr(context, 'Desde')
                                  : tr(
                                      context,
                                      '${v.currencySymbol} ${total.toStringAsFixed(0)} por $days día(s)',
                                    ),
                              style: text.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        for (final spec in specs)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                spec.$1,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                tr(context, spec.$2),
                                style: text.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _compact(BuildContext context) {
    final v = widget.vehicle, scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Hero(
                tag: v.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 118,
                    height: 170,
                    child: v.imagen.isEmpty
                        ? _fallback(context, v)
                        : Image.asset(
                            v.imagen,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _fallback(context, v),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            tr(context, v.nombre),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        SizedBox(
                          width: 30,
                          height: 32,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            tooltip: tr(
                              context,
                              widget.favorite
                                  ? 'Quitar de favoritos'
                                  : 'Agregar a favoritos',
                            ),
                            onPressed: widget.onFavorite,
                            icon: Icon(
                              widget.favorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 21,
                              color: widget.favorite
                                  ? AppTheme.favorite(context)
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      tr(context, v.transmision),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr(context, 'Desde'),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Text(
                      tr(
                        context,
                        '${v.currencySymbol} ${v.precioDiario.toStringAsFixed(0)} / día',
                      ),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (v.companyName != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        tr(context, '${v.companyName} · ${v.branchName ?? ''}'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                    if (v.isPublishedListing) ...[
                      const SizedBox(height: 6),
                      Text(
                        tr(context, 'Disponibilidad por confirmar'),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallback(BuildContext context, Vehiculo v) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Icon(
      v.tipo == 'car' ? Icons.directions_car : Icons.two_wheeler,
      size: 72,
      color: Theme.of(context).colorScheme.primary,
    ),
  );
}

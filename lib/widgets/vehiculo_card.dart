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
  });
  final Vehiculo vehicle;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  @override
  State<VehiculoCard> createState() => _VehiculoCardState();
}

class _VehiculoCardState extends State<VehiculoCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;
    return AnimatedScale(
      scale: _pressed ? .985 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Hero(
                  tag: vehicle.id,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(19),
                    child: SizedBox(
                      width: 116,
                      height: 104,
                      child: Image.asset(
                        vehicle.imagen,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _fallback(vehicle),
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
                        children: [
                          Expanded(
                            child: Text(
                              vehicle.categoria.toUpperCase(),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    letterSpacing: 1.3,
                                    color: AppTheme.chipTextLight,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: widget.onFavorite,
                            visualDensity: VisualDensity.compact,
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                              child: Icon(
                                widget.favorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey(widget.favorite),
                                color: widget.favorite
                                    ? const Color(0xFFE45165)
                                    : null,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        vehicle.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${vehicle.marca} · ${vehicle.asientos} plazas · ${vehicle.transmision}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'S/ ${vehicle.precioDiario.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.chipTextLight,
                                ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '/ día',
                            style: Theme.of(context).textTheme.labelSmall,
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
      ),
    );
  }

  Widget _fallback(Vehiculo vehicle) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [AppTheme.paleBlue, Color(0xFFF7FAFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Icon(
        vehicle.tipo == 'car'
            ? Icons.directions_car_filled_rounded
            : Icons.two_wheeler_rounded,
        size: 50,
        color: AppTheme.blue.withValues(alpha: .7),
      ),
    ),
  );
}

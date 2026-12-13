import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Barra flotante de 4 pestañas. Favoritos vive como filtro dentro de Inicio.
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  static const items = [
    (Icons.home_outlined, Icons.home_rounded, 'Inicio'),
    (Icons.map_outlined, Icons.map_rounded, 'Mapa'),
    (Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Reservas'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Perfil'),
  ];
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? AppTheme.darkSurface : Colors.white;
    final border = dark ? AppTheme.darkLine : AppTheme.line;
    final selectedText = dark ? Colors.white : AppTheme.ink;
    final muted = dark ? AppTheme.darkMuted : AppTheme.slate;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final extra = (MediaQuery.textScalerOf(context).scale(11) - 11).clamp(
      0.0,
      14.0,
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? .4 : .12),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SizedBox(
                height: 68 + extra,
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: Semantics(
                            selected: selectedIndex == i,
                            button: true,
                            label: tr(context, items[i].$3),
                            child: ExcludeSemantics(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => onSelected(i),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AnimatedContainer(
                                      duration: reduce
                                          ? Duration.zero
                                          : const Duration(milliseconds: 220),
                                      curve: Curves.easeOutCubic,
                                      width: 52,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: selectedIndex == i
                                            ? AppTheme.amber
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Icon(
                                        selectedIndex == i
                                            ? items[i].$2
                                            : items[i].$1,
                                        color: selectedIndex == i
                                            ? AppTheme.ink
                                            : muted,
                                        size: 21,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      tr(context, items[i].$3),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: selectedIndex == i
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: selectedIndex == i
                                            ? selectedText
                                            : muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

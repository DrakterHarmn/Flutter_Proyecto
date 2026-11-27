part of '../main.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key, required this.onOpenHistory});

  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final user = app.usuario;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    var itemIndex = 0;

    Widget section(String title, List<Widget> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProfileSectionTitle(title),
        const SizedBox(height: 8),
        _ProfileGroup(children: rows),
      ],
    );

    Widget animate(Widget child) =>
        FadeSlideIn(index: itemIndex++, child: child);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        animate(_ProfileHeader(usuario: user)),
        const SizedBox(height: 16),
        animate(
          Row(
            children: [
              Expanded(
                child: _ProfileStat(
                  value: '${app.reservas.length}',
                  label: 'Reservas',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ProfileStat(
                  value: '${app.favoritos.length}',
                  label: 'Favoritos',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ProfileStat(
                  value: '${app.vehiculos.length}',
                  label: 'Vehículos',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        animate(
          section('MI CUENTA', [
            _ProfileRow(
              icon: Icons.person_outline_rounded,
              title: 'Editar perfil',
              detail: 'Datos personales',
              trailing: const StatusPill('Próximo', kind: StatusKind.next),
            ),
            _ProfileRow(
              icon: Icons.badge_outlined,
              title: 'Licencia de conducir',
              detail: app.licencias.isEmpty
                  ? 'Auto, moto y mototaxi'
                  : '${app.licencias.length} licencia(s) registrada(s)',
              trailing: const StatusPill(
                'Disponible',
                kind: StatusKind.available,
              ),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => DriverLicensesScreen(controller: app),
                ),
              ),
            ),
            _ProfileRow(
              icon: Icons.credit_card_outlined,
              title: 'Métodos de pago',
              detail:
                  app.metodoPagoPreferido?.label ?? 'Elige tu forma de pago',
              trailing: const StatusPill(
                'Disponible',
                kind: StatusKind.available,
              ),
              onTap: () async {
                final method = await showPaymentMethodPicker(
                  context,
                  initial: app.metodoPagoPreferido,
                );
                if (method == null || !context.mounted) return;
                try {
                  await app.changePreferredPayment(method);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Forma de pago guardada: ${method.label}',
                        ),
                      ),
                    );
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No se pudo guardar la forma de pago. Inténtalo de nuevo.',
                        ),
                      ),
                    );
                  }
                }
              },
            ),
            _ProfileRow(
              icon: Icons.history_rounded,
              title: 'Historial de reservas',
              detail: 'Consulta solicitudes anteriores',
              onTap: onOpenHistory,
              trailing: const StatusPill(
                'Disponible',
                kind: StatusKind.available,
              ),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        animate(
          section('PREFERENCIAS', [
            _ProfileRow(
              icon: Icons.notifications_none_rounded,
              title: 'Notificaciones',
              detail: 'Avisos de reserva',
              trailing: const StatusPill('Próximo', kind: StatusKind.next),
            ),
            _ProfileRow(
              icon: Icons.language_rounded,
              title: 'Idioma',
              detail: 'Español',
              onTap: () => _showLanguageSheet(context),
              trailing: const StatusPill(
                'Disponible',
                kind: StatusKind.available,
              ),
            ),
            _ProfileRow(
              icon: Icons.dark_mode_outlined,
              title: 'Modo oscuro',
              detail: isDark ? 'Activado' : 'Desactivado',
              trailing: Switch.adaptive(
                value: app.themeMode == 'dark',
                onChanged: (value) => app.changeTheme(value ? 'dark' : 'light'),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        if (app.signOut != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Cerrar sesión'),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('¿Cerrar sesión?'),
                    content: const Text(
                      'Tus datos locales se conservarán para esta cuenta en este dispositivo.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Cerrar sesión'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                try {
                  await app.signOut!();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No se pudo cerrar sesión. Inténtalo otra vez.',
                        ),
                      ),
                    );
                  }
                }
              },
            ),
          ),
        animate(
          section('SOPORTE', [
            _ProfileRow(
              icon: Icons.support_agent_outlined,
              title: 'Ayuda y soporte',
              detail: 'Emergencias y centro de ayuda',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(builder: (_) => const SoporteScreen()),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ]),
        ),
      ],
    );
  }

  Future<void> _showLanguageSheet(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Idioma', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const ListTile(
                  minTileHeight: 56,
                  leading: Icon(Icons.check_circle_outline),
                  title: Text('Español'),
                  trailing: StatusPill(
                    'Disponible',
                    kind: StatusKind.available,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.usuario});
  final Usuario usuario;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppTheme.navy, AppTheme.blue],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        UserAvatar(usuario: usuario, size: 56, selected: true),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                usuario.nombre.trim().isEmpty ? 'Hola' : usuario.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (usuario.correo.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  usuario.correo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
              ] else
                Text(
                  'Perfil de prueba',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 64),
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ),
  );
}

class _ProfileSectionTitle extends StatelessWidget {
  const _ProfileSectionTitle(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontSize: 13,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class _ProfileGroup extends StatelessWidget {
  const _ProfileGroup({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i < children.length - 1)
            Divider(
              height: 1,
              indent: 52,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
        ],
      ],
    ),
  );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.detail,
    this.onTap,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    leading: Icon(icon, color: AppTheme.navy, size: 21),
    title: Text(
      title,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontWeight: FontWeight.w500),
    ),
    subtitle: Text(
      detail,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
    trailing: trailing,
    onTap: onTap,
  );
}

part of '../main.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key, required this.onOpenHistory});

  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final user = app.displayUser;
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
        const SizedBox(height: 8),
        const SizedBox(height: 16),
        animate(
          section('MI CUENTA', [
            if (app.cloudEnabled) ...[
              _ProfileRow(
                icon: Icons.cloud_sync_outlined,
                title: 'Sincronizar cuenta',
                detail: app.synchronizing
                    ? 'Actualizando…'
                    : 'Recuperar cambios de otros equipos',
                onTap: () async {
                  try {
                    await app.synchronizeAccount();
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr(
                              context,
                              'No se pudo sincronizar. Revisa internet y los permisos de Firestore.',
                            ),
                          ),
                        ),
                      );
                    }
                  }
                },
                trailing: const Icon(Icons.sync),
              ),
            ],
            _ProfileRow(
              icon: Icons.person_outline_rounded,
              title: 'Datos personales',
              detail: app.perfil == null
                  ? 'Completa tu nombre y país'
                  : '${app.perfil!.name} · ${app.perfil!.country}',
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomerProfileScreen(controller: app),
                ),
              ),
            ),
            _ProfileRow(
              icon: Icons.storefront_outlined,
              title: 'Catálogo de empresas',
              detail: '${app.companyCatalog.length} local(es) guardado(s)',
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => CompanyCatalogScreen(controller: app),
                ),
              ),
            ),
            _ProfileRow(
              icon: Icons.badge_outlined,
              title: 'Licencia de conducir',
              detail: app.licencias.isEmpty
                  ? 'Auto, moto y mototaxi'
                  : '${app.licencias.length} licencia(s) registrada(s)',
              trailing: const Icon(Icons.chevron_right_rounded),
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
              detail: app.registeredPayments.isEmpty
                  ? 'Registra una tarjeta o billetera'
                  : '${app.registeredPayments.length} método(s) registrado(s)',
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _openPaymentsProtected(context, app),
            ),
            _ProfileRow(
              icon: Icons.history_rounded,
              title: 'Historial de reservas',
              detail: 'Consulta solicitudes anteriores',
              onTap: onOpenHistory,
              trailing: const Icon(Icons.chevron_right_rounded),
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
              detail: const {
                'es': 'Español',
                'en': 'English',
                'pt': 'Português',
              }[app.languageCode]!,
              onTap: () => _showLanguageSheet(context),
              trailing: const Icon(Icons.chevron_right_rounded),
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
              label: Text(tr(context, 'Cerrar sesión')),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(tr(context, '¿Cerrar sesión?')),
                    content: Text(
                      tr(
                        context,
                        'Los cambios guardados en la nube pertenecen a esta cuenta. Se conservará una copia local en este dispositivo.',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(tr(context, 'Cancelar')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(tr(context, 'Cerrar sesión')),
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
                      SnackBar(
                        content: Text(
                          tr(
                            context,
                            'No se pudo cerrar sesión. Inténtalo otra vez.',
                          ),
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
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr(context, 'Idioma'),
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                for (final entry in const {
                  'es': 'Español',
                  'en': 'English',
                  'pt': 'Português',
                }.entries)
                  ListTile(
                    key: ValueKey('language-${entry.key}'),
                    title: Text(tr(context, entry.value)),
                    trailing: AppScope.of(context).languageCode == entry.key
                        ? Icon(
                            Icons.check,
                            color: Theme.of(sheetContext).colorScheme.primary,
                          )
                        : null,
                    onTap: () async {
                      // El idioma cambia al instante; se guarda detrás.
                      final app = AppScope.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      Navigator.pop(sheetContext);
                      try {
                        await app.changeLanguage(entry.key);
                      } catch (_) {
                        if (context.mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                tr(
                                  context,
                                  'No se pudo guardar el idioma. Revisa la conexión.',
                                ),
                              ),
                            ),
                          );
                        }
                      }
                    },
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
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final profile = app.perfil;
    // Lo que la empresa necesita para revisar una solicitud.
    final checks = <(bool, String)>[
      (
        profile != null &&
            profile.name.trim().isNotEmpty &&
            profile.country.trim().isNotEmpty,
        'nombre y país',
      ),
      (profile?.phone.trim().isNotEmpty == true, 'teléfono'),
      (
        profile?.documentNumber.trim().isNotEmpty == true,
        'número de documento',
      ),
      (app.licencias.isNotEmpty, 'licencia de conducir'),
    ];
    final done = checks.where((c) => c.$1).length;
    final missing = checks.where((c) => !c.$1).map((c) => c.$2).toList();
    const soft = Color(0xFFC9D3DF);
    void edit() => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CustomerProfileScreen(controller: app)),
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.ink,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              UserAvatar(usuario: usuario, size: 58, selected: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      usuario.nombre,
                      style: text.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (usuario.correo.trim().isNotEmpty) usuario.correo,
                        tr(
                          context,
                          profile?.country.isNotEmpty == true
                              ? profile!.country
                              : 'Completa tu perfil',
                        ),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: soft),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: tr(context, 'Editar perfil'),
                onPressed: edit,
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF2E4661)),
                ),
                icon: const Icon(Icons.edit_outlined, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  tr(
                    context,
                    done == checks.length
                        ? 'Perfil listo para reservar'
                        : 'Completa tu perfil para reservar',
                  ),
                  style: text.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                tr(context, '$done de ${checks.length}'),
                style: text.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            label: tr(context, 'Perfil completo'),
            value: '${(done * 100 / checks.length).round()}%',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: done / checks.length,
                minHeight: 8,
                color: AppTheme.amber,
                backgroundColor: const Color(0xFF2E4661),
              ),
            ),
          ),
          if (missing.isNotEmpty) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: edit,
              child: Text(
                tr(context, 'Falta: ${missing.join(', ')}'),
                style: text.bodySmall?.copyWith(color: soft),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileSectionTitle extends StatelessWidget {
  const _ProfileSectionTitle(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2),
    child: Text(
      tr(context, label),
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
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 21),
    title: Text(
      tr(context, title),
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontWeight: FontWeight.w500),
    ),
    subtitle: Text(
      tr(context, detail),
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
    trailing: trailing,
    onTap: onTap,
  );
}

/// Los métodos de pago son una zona protegida: se pide la huella o el PIN
/// del teléfono. Si el teléfono no tiene bloqueo (o es la web), se abre igual.
Future<void> _openPaymentsProtected(
  BuildContext context,
  AppController app,
) async {
  final auth = await DeviceAuth.instance.verify(
    'Confirma tu identidad para ver tus métodos de pago',
  );
  if (!context.mounted) return;
  if (auth.status == DeviceAuthStatus.cancelled ||
      auth.status == DeviceAuthStatus.failed) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(context, auth.message ?? 'Verificación no completada.'),
        ),
      ),
    );
    return;
  }
  await Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => PaymentAccountsScreen(controller: app)),
  );
}

part of '../main.dart';

class SoporteScreen extends StatelessWidget {
  const SoporteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final contacts = [
      soporteConfig.phone,
      soporteConfig.whatsapp,
      soporteConfig.email,
    ];
    return Scaffold(
      appBar: CustomAppBar(title: Text(tr(context, 'Ayuda y soporte'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          FadeSlideIn(
            child: SizedBox(
              height: 64,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _showEmergencySheet(context),
                icon: const Icon(Icons.sos_rounded, size: 25),
                label: Text(
                  tr(context, 'Emergencia'),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _SupportSectionTitle('CANALES DE ATENCIÓN'),
          const SizedBox(height: 8),
          _SupportGroup(
            children: [
              for (var i = 0; i < contacts.length; i++)
                _DisabledContactRow(
                  contact: contacts[i],
                  icon: [
                    Icons.phone_outlined,
                    Icons.chat_bubble_outline,
                    Icons.mail_outline,
                  ][i],
                ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              tr(
                context,
                'No hay canales de atención configurados. Esta app no ofrece respuesta de una empresa.',
              ),
              style: TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(height: 24),
          const _SupportSectionTitle('SEGURO Y PÓLIZA'),
          const SizedBox(height: 8),
          _SupportGroup(
            children: [
              _ExampleInfoRow(
                icon: Icons.health_and_safety_outlined,
                title: 'Aseguradora',
                detail: soporteConfig.insurer,
              ),
              Divider(
                height: 1,
                indent: 52,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              _ExampleInfoRow(
                icon: Icons.description_outlined,
                title: 'Póliza',
                detail: soporteConfig.policy,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _SupportSectionTitle('AYUDA'),
          const SizedBox(height: 8),
          _SupportGroup(
            children: [
              ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                leading: Icon(
                  Icons.help_outline_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  tr(context, 'Centro de ayuda'),
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  tr(context, 'Reservas, cuenta, pagos y seguro'),
                  style: TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CentroAyudaScreen(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showEmergencySheet(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      sheetAnimationStyle: reduceMotion
          ? const AnimationStyle(
              duration: Duration.zero,
              reverseDuration: Duration.zero,
            )
          : null,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'Números de emergencia'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                for (final (label, number) in soporteConfig.emergencyNumbers)
                  ListTile(
                    minTileHeight: 64,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(tr(context, label)),
                    subtitle: Text(
                      tr(context, number),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    trailing: IconButton(
                      tooltip: tr(context, 'Copiar $number'),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: number));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(tr(context, '$number copiado')),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_outlined),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    context,
                    'La app no atiende ni inicia llamadas. Verifica los números y la disponibilidad del servicio en fuentes oficiales.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SupportSectionTitle extends StatelessWidget {
  const _SupportSectionTitle(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(
    tr(context, label),
    style: Theme.of(context).textTheme.labelMedium?.copyWith(
      fontSize: 13,
      letterSpacing: 1.1,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _SupportGroup extends StatelessWidget {
  const _SupportGroup({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(mainAxisSize: MainAxisSize.min, children: children),
  );
}

class _DisabledContactRow extends StatelessWidget {
  const _DisabledContactRow({required this.contact, required this.icon});
  final SupportContact contact;
  final IconData icon;
  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    leading: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
    title: Text(
      tr(context, contact.label),
      style: const TextStyle(fontWeight: FontWeight.w500),
    ),
    subtitle: Text(
      tr(context, contact.available ? contact.value : 'EJEMPLO — reemplaza'),
      style: const TextStyle(fontSize: 12),
    ),
    trailing: const StatusPill('EJEMPLO', kind: StatusKind.example),
    enabled: false,
    onTap: null,
  );
}

class _ExampleInfoRow extends StatelessWidget {
  const _ExampleInfoRow({
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    leading: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
    title: Text(
      tr(context, title),
      style: const TextStyle(fontWeight: FontWeight.w500),
    ),
    subtitle: Text(tr(context, detail), style: const TextStyle(fontSize: 12)),
    trailing: const StatusPill('EJEMPLO', kind: StatusKind.example),
    enabled: false,
  );
}

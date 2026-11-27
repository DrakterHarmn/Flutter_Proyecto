part of '../main.dart';

class CentroAyudaScreen extends StatefulWidget {
  const CentroAyudaScreen({super.key});

  @override
  State<CentroAyudaScreen> createState() => _CentroAyudaScreenState();
}

class _CentroAyudaScreenState extends State<CentroAyudaScreen> {
  static const _categories = ['Reservas', 'Cuenta', 'Pagos', 'Seguro'];
  final _search = TextEditingController();
  String _category = 'Reservas';
  String? _expanded;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final questions = soporteConfig.faq
        .where(
          (item) =>
              item.category == _category &&
              (query.isEmpty ||
                  '${item.question} ${item.answer}'.toLowerCase().contains(
                    query,
                  )),
        )
        .toList();
    return Scaffold(
      appBar: CustomAppBar(title: Text(tr(context, 'Centro de ayuda'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          FadeSlideIn(
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() => _expanded = null),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: tr(context, 'Buscar una duda'),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tr(context, 'CATEGORÍAS'),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 13,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final category in _categories) ...[
                  ChoiceChip(
                    label: Text(tr(context, category)),
                    selected: _category == category,
                    selectedColor: Theme.of(context).colorScheme.primary,
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.light
                        ? AppTheme.paleBlue
                        : Theme.of(context).colorScheme.surfaceContainerLow,
                    side: BorderSide(
                      color: _category == category
                          ? Colors.transparent
                          : AppTheme.chipTextLight,
                    ),
                    labelStyle: TextStyle(
                      color: _category == category
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).brightness == Brightness.light
                          ? AppTheme.chipTextLight
                          : AppTheme.chipTextDark,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() {
                      _category = category;
                      _expanded = null;
                    }),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tr(context, _category).toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 13,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (questions.isEmpty)
            const EmptyState(
              title: 'Sin resultados',
              message: 'Prueba otra palabra o categoría.',
            ),
          for (var i = 0; i < questions.length; i++)
            FadeSlideIn(
              index: i,
              child: _HelpQuestionTile(
                question: questions[i],
                expanded: _expanded == questions[i].id,
                onToggle: questions[i].example
                    ? null
                    : () => setState(
                        () => _expanded = _expanded == questions[i].id
                            ? null
                            : questions[i].id,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HelpQuestionTile extends StatelessWidget {
  const _HelpQuestionTile({
    required this.question,
    required this.expanded,
    required this.onToggle,
  });
  final HelpQuestion question;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Semantics(
          button: !question.example,
          enabled: !question.example,
          expanded: expanded,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tr(context, question.question),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (question.example)
                    const StatusPill('EJEMPLO', kind: StatusKind.example)
                  else
                    Icon(
                      expanded ? Icons.remove_rounded : Icons.add_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: expanded && !question.example
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tr(context, question.answer),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        if (question.example)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                tr(context, 'EJEMPLO — reemplaza'),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

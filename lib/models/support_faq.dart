class SupportFaq {
  const SupportFaq(this.group, this.question, this.answer);
  final String group, question, answer;

  static List<SupportFaq> filter(
    Iterable<SupportFaq> items, {
    String query = '',
    String group = 'Todos',
  }) {
    final normalized = query.trim().toLowerCase();
    return items
        .where(
          (item) =>
              (group == 'Todos' || item.group == group) &&
              (normalized.isEmpty ||
                  '${item.group} ${item.question} ${item.answer}'
                      .toLowerCase()
                      .contains(normalized)),
        )
        .toList(growable: false);
  }
}

class SupportRecord {
  const SupportRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.occurredAt,
    required this.location,
    this.photoNames = const [],
    this.status = 'open',
  });

  final String id, kind, title, description, location, status;
  final DateTime occurredAt;
  final List<String> photoNames;
}

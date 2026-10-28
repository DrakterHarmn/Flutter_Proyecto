/// Raw legacy rows. The reader never updates or removes the source file.
class LegacySnapshot {
  const LegacySnapshot(this.tables);
  final Map<String, List<Map<String, Object?>>> tables;
  List<Map<String, Object?>> rows(String table) => tables[table] ?? const [];
}

typedef LegacyLoader = Future<LegacySnapshot?> Function();

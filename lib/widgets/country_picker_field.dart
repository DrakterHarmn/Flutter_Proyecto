import 'package:flutter/material.dart';

import '../data/countries.dart';
import '../l10n/app_strings.dart';

String normalizeCountrySearch(String value) {
  const from = 'áàäâãåéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaaeeeeiiiiooooouuuunc';
  var result = value.toLowerCase();
  for (var i = 0; i < from.length; i++) {
    result = result.replaceAll(from[i], to[i]);
  }
  return result.trim();
}

String? countryCodeFor(String value) {
  final search = normalizeCountrySearch(value);
  for (final entry in countryNames.entries) {
    if (entry.key.toLowerCase() == search ||
        entry.value.values.any(
          (name) => normalizeCountrySearch(name) == search,
        )) {
      return entry.key;
    }
  }
  return null;
}

String countryLabel(BuildContext context, String value) {
  final code = countryCodeFor(value);
  return countryNames[code]?[Localizations.localeOf(context).languageCode] ??
      value;
}

class CountryPickerField extends StatelessWidget {
  const CountryPickerField({
    super.key,
    required this.value,
    required this.onSelected,
    this.enabled = true,
  });
  final String value;
  final ValueChanged<String> onSelected;
  final bool enabled;
  @override
  Widget build(BuildContext context) => FormField<String>(
    initialValue: value,
    validator: (v) => trNullable(
      context,
      v == null || v.trim().isEmpty ? tr(context, 'Indica tu país.') : null,
    ),
    builder: (field) => InkWell(
      key: const ValueKey('open-country-picker'),
      borderRadius: BorderRadius.circular(18),
      onTap: !enabled
          ? null
          : () async {
              final code = await showModalBottomSheet<String>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (_) => _CountryList(selected: countryCodeFor(value)),
              );
              if (code == null || !context.mounted) return;
              final name = countryNames[code]!['es']!;
              field.didChange(name);
              onSelected(name);
            },
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: InputDecoration(
          labelText: tr(context, 'País'),
          prefixIcon: const Icon(Icons.public),
          suffixIcon: const Icon(Icons.expand_more),
          errorText: trNullable(context, field.errorText),
          enabled: enabled,
        ),
        child: Text(
          tr(
            context,
            value.isEmpty
                ? tr(context, 'Selecciona tu país')
                : countryLabel(context, value),
          ),
        ),
      ),
    ),
  );
}

class _CountryList extends StatefulWidget {
  const _CountryList({this.selected});
  final String? selected;
  @override
  State<_CountryList> createState() => _CountryListState();
}

class _CountryListState extends State<_CountryList> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final rows =
        countryNames.entries
            .where(
              (entry) =>
                  query.isEmpty ||
                  entry.key.toLowerCase().contains(query) ||
                  entry.value.values.any(
                    (name) => normalizeCountrySearch(name).contains(query),
                  ),
            )
            .toList()
          ..sort(
            (a, b) =>
                normalizeCountrySearch(a.value[language]!)
                    .compareTo(normalizeCountrySearch(b.value[language]!)),
          );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .75,
          child: Column(
            children: [
              Text(
                tr(context, 'Selecciona tu país'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('country-search'),
                onChanged: (s) =>
                    setState(() => query = normalizeCountrySearch(s)),
                decoration: InputDecoration(
                  hintText: tr(context, 'Buscar país'),
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: rows.isEmpty
                    ? Center(child: Text(tr(context, 'Sin resultados')))
                    : ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          return ListTile(
                            key: ValueKey('country-${row.key}'),
                            title: Text(tr(context, row.value[language]!)),
                            subtitle: Text(tr(context, row.key)),
                            trailing: row.key == widget.selected
                                ? Icon(
                                    Icons.check,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  )
                                : null,
                            onTap: () => Navigator.pop(context, row.key),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Offline, explicit translations. Account data and provider prices are not translated.
class AppStrings {
  static final locale = ValueNotifier(const Locale('es'));
  static Map<String, dynamic> _catalog = {};
  static final Map<String, RegExp> _patterns = {};
  static Future<void> load() async {
    _catalog = jsonDecode(
      await rootBundle.loadString('assets/data/translations.json'),
    ) as Map<String, dynamic>;
    _patterns.clear();
    for (final key in _catalog.keys.where(
      (s) =>
          s.contains(RegExp(r'\{\d+\}')) &&
          RegExp(r'[A-Za-záéíóúñ]')
              .hasMatch(s.replaceAll(RegExp(r'\{\d+\}'), '')),
    )) {
      final parts = key
          .split(RegExp(r'\{\d+\}'))
          .map(RegExp.escape)
          .join('(.*?)');
      _patterns[key] = RegExp('^$parts\$', dotAll: true);
    }
  }

  static String translate(String code, String value) {
    if (code == 'es') return value;
    final direct = _catalog[value];
    if (direct != null) return (direct as Map)[code] as String? ?? value;
    for (final entry in _patterns.entries) {
      final match = entry.value.firstMatch(value);
      if (match == null) continue;
      final target = (_catalog[entry.key] as Map)[code] as String?;
      if (target == null) return value;
      return target.replaceAllMapped(
        RegExp(r'\{(\d+)\}'),
        (m) => match.group(int.parse(m[1]!) + 1) ?? '',
      );
    }
    return value;
  }
}

String tr(BuildContext context, String text) => AppStrings.translate(
  (Localizations.maybeLocaleOf(context) ?? AppStrings.locale.value)
      .languageCode,
  text,
);
String? trNullable(BuildContext context, String? text) =>
    text == null ? null : tr(context, text);

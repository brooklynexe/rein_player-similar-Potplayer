import 'package:flutter/material.dart';

enum AppLanguage {
  english('en_US', 'English (US)'),
  indonesian('id', 'Bahasa Indonesia');

  const AppLanguage(this.code, this.displayName);

  final String code;
  final String displayName;

  Locale get locale {
    if (code.contains('_')) {
      final parts = code.split('_');
      return Locale(parts.first, parts.last);
    }
    return Locale(code);
  }

  static AppLanguage fromCode(String? code) {
    final normalizedCode = code?.replaceAll('-', '_');
    if (normalizedCode == 'id') return AppLanguage.indonesian;
    if (normalizedCode == 'en' || normalizedCode == 'en_US') {
      return AppLanguage.english;
    }
    return AppLanguage.english;
  }

  /// Picks the closest supported language for the given device locale,
  /// falling back to English when nothing matches.
  static AppLanguage fromDeviceLocale(Locale? deviceLocale) {
    if (deviceLocale == null) return AppLanguage.english;
    for (final language in AppLanguage.values) {
      if (language.code == deviceLocale.languageCode) return language;
    }
    for (final language in AppLanguage.values) {
      if (language.code.split('_').first == deviceLocale.languageCode) {
        return language;
      }
    }
    return AppLanguage.english;
  }
}

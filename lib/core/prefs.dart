import 'package:flutter/material.dart';

/// Tuỳ chọn giao diện, lưu trong bảng AppSettings.
class Prefs {
  const Prefs({this.languageCode, this.themeMode = ThemeMode.system, this.textScale = 1.0});

  final String? languageCode; // null = theo máy
  final ThemeMode themeMode;
  final double textScale; // 1.0 / 1.15 / 1.3 (docs/10 mục 6)

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  Prefs copyWith({
    String? languageCode,
    bool clearLanguage = false,
    ThemeMode? themeMode,
    double? textScale,
  }) =>
      Prefs(
        languageCode: clearLanguage ? null : (languageCode ?? this.languageCode),
        themeMode: themeMode ?? this.themeMode,
        textScale: textScale ?? this.textScale,
      );

  static Prefs fromMap(Map<String, String> m) => Prefs(
        languageCode: const {'vi', 'en'}.contains(m['lang']) ? m['lang'] : null,
        themeMode: switch (m['theme']) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        textScale: double.tryParse(m['textScale'] ?? '') ?? 1.0,
      );
}

const kTextScales = [1.0, 1.15, 1.3];

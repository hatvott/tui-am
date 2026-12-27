import 'package:flutter/material.dart';

/// Tuỳ chọn giao diện, lưu trong bảng AppSettings.
class Prefs {
  const Prefs({this.languageCode, this.themeMode = ThemeMode.system, this.textScale = 1.0,
      this.notifEnabled = false,
      this.notifPackages = const <String>{}});

  final String? languageCode; // null = theo máy
  final ThemeMode themeMode;
  final double textScale; // 1.0 / 1.15 / 1.3 (docs/10 mục 6)
  final bool notifEnabled; // YC-11: đọc thông báo ngân hàng Android, mặc định tắt
  final Set<String> notifPackages; // app ngân hàng người dùng đã chọn

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  Prefs copyWith({
    String? languageCode,
    bool clearLanguage = false,
    ThemeMode? themeMode,
    double? textScale,
    bool? notifEnabled,
    Set<String>? notifPackages,
  }) =>
      Prefs(
        languageCode: clearLanguage ? null : (languageCode ?? this.languageCode),
        themeMode: themeMode ?? this.themeMode,
        textScale: textScale ?? this.textScale,
        notifEnabled: notifEnabled ?? this.notifEnabled,
        notifPackages: notifPackages ?? this.notifPackages,
      );

  static Prefs fromMap(Map<String, String> m) => Prefs(
        languageCode: const {'vi', 'en'}.contains(m['lang']) ? m['lang'] : null,
        themeMode: switch (m['theme']) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        textScale: double.tryParse(m['textScale'] ?? '') ?? 1.0,
        notifEnabled: m['notifEnabled'] == '1',
        notifPackages: (m['notifPackages'] ?? '').split(',').where((e) => e.isNotEmpty).toSet(),
      );
}

const kTextScales = [1.0, 1.15, 1.3];

import 'package:flutter/material.dart';

/// Màu theo docs/giao_dien/DESIGN.md mục 1 (nguồn duy nhất; không hex cứng ở nơi khác).
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.thu,
    required this.chi,
    required this.mute,
    required this.ok,
    required this.coin,
    required this.edge,
    required this.track,
    required this.line,
    required this.accBorder,
  });

  final Color thu, chi, mute, ok, coin, edge, track, line;

  /// Viền nâu của vật màu cam ở chế độ sáng (cam trên kem chỉ 2,34:1); trong suốt ở chế độ tối.
  final Color accBorder;

  static const light = AppColors(
    thu: Color(0xFF2F7D4A),
    chi: Color(0xFFB5441F),
    mute: Color(0xFF7A5A44),
    ok: Color(0xFFBFE3B4),
    coin: Color(0xFFFFC93C),
    edge: Color(0xFF8F6F58),
    track: Color(0xFFF3E3C7),
    line: Color(0xFFEBD9BD),
    accBorder: Color(0xFF4A2C17),
  );
  static const dark = AppColors(
    thu: Color(0xFF7FD48F),
    chi: Color(0xFFFF9E80),
    mute: Color(0xFFD8BFA8),
    ok: Color(0xFF3C5A3A),
    coin: Color(0xFFFFC93C),
    edge: Color(0xFFA88F7B),
    track: Color(0xFF4F3B2E),
    line: Color(0xFF4A3829),
    accBorder: Color(0x00000000),
  );

  @override
  AppColors copyWith() => this;
  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => this;
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

const _acc = Color(0xFFF08A24);
const _onAcc = Color(0xFF4A2C17);
const double kRadius = 22;
const double kMinTap = 48;

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final c = dark ? AppColors.dark : AppColors.light;
  final bg = dark ? const Color(0xFF2B1E17) : const Color(0xFFFFF6E6);
  final card = dark ? const Color(0xFF3A2A21) : const Color(0xFFFFFFFF);
  final ink = dark ? const Color(0xFFFFF6E6) : const Color(0xFF4A2C17);

  final scheme = ColorScheme(
    brightness: b,
    primary: _acc,
    onPrimary: _onAcc,
    secondary: c.ok,
    onSecondary: ink,
    error: ink, // không dùng đỏ (DESIGN.md)
    onError: bg,
    surface: bg,
    onSurface: ink,
    surfaceContainerHighest: card,
    outline: c.edge,
    outlineVariant: c.line,
  );

  final borderAcc = BorderSide(color: c.accBorder, width: dark ? 0 : 2.5);
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(kRadius)),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    canvasColor: bg,
    extensions: [c],
    textTheme: Typography.material2021(platform: TargetPlatform.android).black
        .apply(bodyColor: ink, displayColor: ink, fontFamily: null)
        .copyWith(
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
          titleMedium: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: ink),
          bodyMedium: TextStyle(fontSize: 16, color: ink),
          bodySmall: TextStyle(fontSize: 13, color: c.mute),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _acc,
        foregroundColor: _onAcc,
        disabledBackgroundColor: Colors.transparent,
        disabledForegroundColor: c.mute,
        minimumSize: const Size(kMinTap, 56),
        shape: shape,
        side: borderAcc,
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(kMinTap, kMinTap),
        shape: shape,
        side: BorderSide(color: c.edge, width: 1.5),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(kMinTap, kMinTap),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: card,
      selectedColor: _acc,
      side: BorderSide(color: c.edge),
      labelStyle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      secondaryLabelStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: _onAcc,
      ),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: c.edge),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: c.edge),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: ink, width: 2),
      ),
      hintStyle: TextStyle(color: c.mute),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: _acc,
      height: 76,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink),
      ),
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: ink)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? const Color(0xFFFFF6E6) : const Color(0xFF4A2C17),
      contentTextStyle: TextStyle(
        color: dark ? const Color(0xFF4A2C17) : const Color(0xFFFFF6E6),
        fontSize: 16,
      ),
      actionTextColor: dark ? const Color(0xFF4A2C17) : _acc,
      behavior: SnackBarBehavior.floating,
      shape: const StadiumBorder(),
    ),
    dividerColor: c.line,
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? _acc : c.edge,
      ),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      // Viền nâu khi bật để công tắc cam đạt tương phản 3:1 (rà soát UX S1).
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accBorder : null,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(1.5),
    ),
  );
}

/// Chữ số bằng nhau (tabular) cho cột tiền.
const tabular = [FontFeature.tabularFigures()];

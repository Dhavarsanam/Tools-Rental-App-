import 'package:flutter/material.dart';

/// App palette. Two themes: white (primary, default) and black (secondary).
/// Accent colours are shared; surfaces/text switch with [light].
class C {
  static bool light = true;

  static Color get bg =>
      light ? const Color(0xFFF3F4F9) : const Color(0xFF07090E);
  static Color get surface => light ? Colors.white : const Color(0xFF11151D);
  static Color get surface2 =>
      light ? const Color(0xFFE9ECF3) : const Color(0xFF1A202C);
  static Color get fg => light ? const Color(0xFF0E1118) : Colors.white;
  static Color get fg2 => fg.withValues(alpha: light ? .72 : .70);
  static Color get fg3 => fg.withValues(alpha: light ? .5 : .60);
  static Color get muted =>
      light ? const Color(0xFF677088) : const Color(0xFF8A93A8);
  static Color get line =>
      light ? const Color(0x1F0E1118) : const Color(0x1AFFFFFF);

  static const accent = Color(0xFFFFB020);
  static const accent2 = Color(0xFFFF6B35);
  static const teal = Color(0xFF2DD4BF);
  static const violet = Color(0xFF8B5CF6);
  static const success = Color(0xFF34D399);
  static const danger = Color(0xFFFB7185);

  static const accentGradient = LinearGradient(
    colors: [accent, accent2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class T {
  static TextStyle get h1 => TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: C.fg,
    height: 1.1,
  );
  static TextStyle get h2 => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: C.fg,
  );
  static TextStyle get h3 => TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: C.fg,
  );
  static TextStyle get body =>
      TextStyle(fontSize: 14, height: 1.5, color: C.fg2);
  static TextStyle get small =>
      TextStyle(fontSize: 12, color: C.muted, fontWeight: FontWeight.w500);
  static TextStyle get label => TextStyle(
    fontSize: 11,
    color: C.muted,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: C.light ? Brightness.light : Brightness.dark,
    useMaterial3: true,
  );
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    colorScheme:
        (C.light ? const ColorScheme.light() : const ColorScheme.dark())
            .copyWith(
              primary: C.accent,
              secondary: C.accent2,
              surface: C.surface,
              onPrimary: const Color(0xFF1A1000),
            ),
    textTheme: base.textTheme.apply(bodyColor: C.fg, displayColor: C.fg),
    splashFactory: InkSparkle.splashFactory,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.fg.withValues(alpha: C.light ? .045 : .05),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: TextStyle(color: C.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: C.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: C.accent, width: 1.4),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: C.surface,
      rangeSelectionBackgroundColor: C.accent.withValues(alpha: 0.2),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.light ? const Color(0xFF151A24) : C.surface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

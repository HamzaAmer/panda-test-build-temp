import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// PANDA identity tokens (approved preview + Salah's reference design).
/// Black brush + sky ink splash + clean white. One accent, one grey family,
/// one radius scale (DESIGN.md).
abstract final class PandaColors {
  static const ink = Color(0xFF0C0E12);
  static const sky = Color(0xFF63C6F1);
  static const deep = Color(0xFF0A6C8F);
  static const softBlue = Color(0xFFEAF7FD);
  static const background = Color(0xFFF3FAFD);
  static const border = Color(0xFFBFD8E6);
  static const mutedText = Color(0xFF2B3642);
  static const surface = Colors.white;
  static const darkSurface = Color(0xFF14181F);
  static const darkSurface2 = Color(0xFF1C232D);

  /// Red is for message/notification badges and discount tags only.
  static const badgeRed = Color(0xFFE53935);
  static const amber = Color(0xFFF5A623);
  static const success = Color(0xFF1E9E6A);
}

abstract final class PandaRadius {
  static const sm = 10.0;
  static const md = 14.0;
  static const card = 18.0;
  static const lg = 24.0;
  static const pill = 999.0;
}

ThemeData pandaTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: PandaColors.deep,
    primary: PandaColors.deep,
    secondary: PandaColors.sky,
    surface: PandaColors.surface,
    onSurface: PandaColors.ink,
  );
  const body = TextTheme(
    bodyLarge: TextStyle(fontFamily: 'IBMPlexSansArabic', fontSize: 15),
    bodyMedium: TextStyle(fontFamily: 'IBMPlexSansArabic', fontSize: 14),
    bodySmall: TextStyle(fontFamily: 'IBMPlexSansArabic', fontSize: 12.5),
    labelLarge: TextStyle(fontFamily: 'IBMPlexSansArabic', fontSize: 14, fontWeight: FontWeight.w600),
  );
  const headings = TextTheme(
    displaySmall: TextStyle(fontFamily: 'Cairo', fontSize: 30),
    headlineSmall: TextStyle(fontFamily: 'Cairo', fontSize: 22),
    titleLarge: TextStyle(fontFamily: 'Cairo', fontSize: 19),
    titleMedium: TextStyle(fontFamily: 'Cairo', fontSize: 16),
    titleSmall: TextStyle(fontFamily: 'Cairo', fontSize: 14),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'IBMPlexSansArabic',
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    colorScheme: scheme,
    scaffoldBackgroundColor: PandaColors.background,
    textTheme: body.copyWith(
      displaySmall: headings.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: PandaColors.ink,
      ),
      headlineSmall: headings.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: PandaColors.ink,
      ),
      titleLarge: headings.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: PandaColors.ink,
      ),
      titleMedium: headings.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: PandaColors.ink,
      ),
      bodyMedium: body.bodyMedium?.copyWith(color: PandaColors.ink),
      bodySmall: body.bodySmall?.copyWith(color: PandaColors.mutedText),
    ),
    cardTheme: CardThemeData(
      color: PandaColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PandaRadius.card),
      ),
      shadowColor: PandaColors.ink.withValues(alpha: 0.08),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: PandaColors.deep,
        foregroundColor: Colors.white,
        minimumSize: const Size(44, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PandaRadius.pill),
        ),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PandaRadius.pill),
      ),
      side: const BorderSide(color: PandaColors.border),
      backgroundColor: PandaColors.surface,
      selectedColor: PandaColors.softBlue,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PandaColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        borderSide: const BorderSide(color: PandaColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        borderSide: const BorderSide(color: PandaColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PandaRadius.pill),
        borderSide: const BorderSide(color: PandaColors.deep, width: 1.6),
      ),
    ),
  );
}

/// Tabular figures for prices and counters (DESIGN.md).
TextStyle priceStyle({double size = 16, Color color = PandaColors.ink}) {
  return TextStyle(
    fontFamily: 'Cairo',
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// ATLAS identity tokens (approved preview + Salah's reference design).
/// Black brush + sky ink splash + clean white. One accent, one grey family,
/// one radius scale (DESIGN.md).
abstract final class PandaColors {
  static const ink = Color(0xFF0C0E12);
  static const sky = Color(0xFF63C6F1);
  static const deep = Color(0xFF0A6C8F);
  static const softBlue = Color(0xFFEAF7FD);
  static const background = Color(0xFFF3FAFD);
  static const border = Color(0xFFDCE9F2);
  static const grey500 = Color(0xFF5B6B7A);
  static const grey700 = Color(0xFF2B3642);
  static const grey300 = Color(0xFFB9CBD8);
  static const grey100 = Color(0xFFEAF2F8);
  static const warn = Color(0xFFB45309);
  static const warnBg = Color(0xFFFDF0DC);
  static const okBg = Color(0xFFE2F5EC);
  static const mutedText = Color(0xFF2B3642);
  static const surface = Colors.white;
  static const darkSurface = Color(0xFF14181F);
  static const darkSurface2 = Color(0xFF1C232D);

  /// Red is for message/notification badges and discount tags only.
  static const badgeRed = Color(0xFFE53935);
  static const amber = Color(0xFFE8A33D);
  static const success = Color(0xFF0E7A5F);
}

abstract final class PandaRadius {
  static const sm = 10.0;
  static const md = 16.0;
  static const card = 16.0;
  static const lg = 22.0;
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
    bodyLarge: TextStyle(fontFamily: 'Thmanyah', fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontFamily: 'Thmanyah', fontSize: 15, height: 1.5),
    bodySmall: TextStyle(fontFamily: 'Thmanyah', fontSize: 13.5, height: 1.45),
    labelLarge: TextStyle(
        fontFamily: 'Thmanyah',
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.35),
  );
  const headings = TextTheme(
    displaySmall: TextStyle(fontFamily: 'Thmanyah', fontSize: 30),
    headlineSmall: TextStyle(fontFamily: 'Thmanyah', fontSize: 22),
    titleLarge: TextStyle(fontFamily: 'Thmanyah', fontSize: 19),
    titleMedium: TextStyle(fontFamily: 'Thmanyah', fontSize: 16),
    titleSmall: TextStyle(fontFamily: 'Thmanyah', fontSize: 15),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Thmanyah',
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
        textStyle: const TextStyle(
            fontFamily: 'Thmanyah', fontWeight: FontWeight.w700),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      minVerticalPadding: 10,
      titleTextStyle: TextStyle(
        fontFamily: 'Thmanyah',
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: PandaColors.ink,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: 'Thmanyah',
        fontSize: 13.5,
        height: 1.45,
        color: PandaColors.mutedText,
      ),
    ),
    chipTheme: ChipThemeData(
      labelStyle: const TextStyle(
        fontFamily: 'Thmanyah',
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: PandaColors.ink,
      ),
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
    fontFamily: 'Thmanyah',
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

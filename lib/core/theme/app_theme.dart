import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const primary = Color(0xFF5B32E6);
  static const secondary = Color(0xFF8B5CF6);
  static const ink = Color(0xFF18181B);
  static const muted = Color(0xFF71717A);
  static const background = Color(0xFFF8F7FC);
  static const gradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static ThemeData light() => _theme(Brightness.light);
  static ThemeData dark() => _theme(Brightness.dark);
  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
        primary: primary, secondary: secondary, error: const Color(0xFFEF4444));
    final base = GoogleFonts.interTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(
        bodyColor: dark ? Colors.white : ink,
        displayColor: dark ? Colors.white : ink);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: base.copyWith(
        headlineLarge: base.headlineLarge
            ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.2),
        headlineMedium: base.headlineMedium
            ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.8),
        titleLarge: base.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.3),
        titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        bodyMedium: base.bodyMedium?.copyWith(
            color: dark ? const Color(0xFFB8B8C2) : muted, height: 1.5),
      ),
      scaffoldBackgroundColor: dark ? const Color(0xFF111116) : background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: base.titleLarge?.copyWith(
            fontWeight: FontWeight.w800, color: dark ? Colors.white : ink),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? const Color(0xFF1C1C23) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF1C1C23) : Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: primary, width: 1.5)),
        labelStyle: const TextStyle(color: muted),
      ),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      )),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
      }),
      dividerColor: Colors.transparent,
    );
  }
}

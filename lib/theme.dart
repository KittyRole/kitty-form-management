import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

/// Dark blue + white palette.
class AppTheme {
  static const navy = Color(0xFF14284B); // primary dark blue
  static const navyDeep = Color(0xFF0B1730); // dark-mode background
  static const navySurface = Color(0xFF12223F); // dark-mode cards
  static const navySurfaceHigh = Color(0xFF1A2E52);
  static const blueAccent = Color(0xFF8FB4FF); // primary in dark mode
  static const paleBlue = Color(0xFFE8EEF8); // light-mode tint

  static ColorScheme get _light =>
      ColorScheme.fromSeed(
        seedColor: navy,
        brightness: Brightness.light,
      ).copyWith(
        primary: navy,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD6E0F2),
        onPrimaryContainer: navy,
        secondary: const Color(0xFF3D5A8A),
        secondaryContainer: paleBlue,
        onSecondaryContainer: navy,
        surface: Colors.white,
        onSurface: const Color(0xFF14213D),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: const Color(0xFFF8FAFD),
        surfaceContainer: const Color(0xFFF3F6FB),
        surfaceContainerHigh: const Color(0xFFEDF1F8),
        surfaceContainerHighest: paleBlue,
        outline: const Color(0xFF8A99B5),
        outlineVariant: const Color(0xFFD3DBE8),
      );

  static ColorScheme get _dark =>
      ColorScheme.fromSeed(
        seedColor: navy,
        brightness: Brightness.dark,
      ).copyWith(
        primary: blueAccent,
        onPrimary: navyDeep,
        primaryContainer: const Color(0xFF233D6B),
        onPrimaryContainer: Colors.white,
        secondary: const Color(0xFFB4C8EC),
        secondaryContainer: const Color(0xFF1E3560),
        onSecondaryContainer: Colors.white,
        surface: navyDeep,
        onSurface: Colors.white,
        surfaceContainerLowest: navySurface,
        surfaceContainerLow: const Color(0xFF0F1E39),
        surfaceContainer: navySurface,
        surfaceContainerHigh: navySurfaceHigh,
        surfaceContainerHighest: const Color(0xFF213864),
        outline: const Color(0xFF6F83A8),
        outlineVariant: const Color(0xFF2A4170),
      );

  static ThemeData light() => _build(_light);
  static ThemeData dark() => _build(_dark);

  static ThemeData _build(ColorScheme cs) {
    final isDark = cs.brightness == Brightness.dark;
    final radius = BorderRadius.circular(10);
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: isDark ? navyDeep : const Color(0xFFF5F7FB),
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? navySurface : navy,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? navySurface : Colors.white,
        indicatorColor: cs.primaryContainer,
        selectedIconTheme: IconThemeData(color: cs.onPrimaryContainer),
        selectedLabelTextStyle: TextStyle(
          color: cs.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? navySurface : Colors.white,
        indicatorColor: cs.primaryContainer,
      ),
      cardTheme: CardThemeData(
        color: cs.surfaceContainerLowest,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cs.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF0F1E39) : Colors.white,
        border: OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: cs.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? blueAccent : navy,
        foregroundColor: isDark ? navyDeep : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: cs.outlineVariant),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(color: cs.outlineVariant),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll(true),
        thickness: const WidgetStatePropertyAll(8),
        radius: const Radius.circular(8),
        thumbColor: WidgetStatePropertyAll(cs.outline.withValues(alpha: 0.6)),
      ),
    );
  }
}

/// Desktop-friendly scrolling: drag with mouse/trackpad too, always
/// show scrollbars.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

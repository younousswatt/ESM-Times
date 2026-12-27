import 'package:material_ui/material_ui.dart';

abstract class ThemePerso {
  static final ThemeData modeClair = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: const Color(0xFF123C2A),
      primary: const Color(0xFF123C2A),
      secondary: const Color(0xFFDCEB9B),
      tertiary: const Color(0xFFDCEADB),
      surface: const Color(0xFFFAF6ED),
      error: Colors.red,
    ),
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFFAF6ED),
      foregroundColor: Color(0xFF123C2A),
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
  );

  static final ThemeData modeSombre = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: const Color(0xFF123C2A),
      primary: const Color(0xFFDCEB9B),
      onPrimary: const Color(0xFF123C2A),
      secondary: const Color(0xFFDCEADB),
      tertiary: const Color(0xFFF1E7D7),
      surface: const Color(0xFF0F1A14),
      error: Colors.red,
    ),
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F1A14),
      foregroundColor: Color(0xFFDCEB9B),
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
  );
}
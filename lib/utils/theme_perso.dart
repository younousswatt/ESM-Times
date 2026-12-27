import 'package:material_ui/material_ui.dart';

abstract class ThemePerso {
  static const vert = Color(0xFF123C2A);
  static const vertPale = Color(0xFFDCEADB);
  static const creme = Color(0xFFFAF6ED);
  static const citron = Color(0xFFDCEB9B);
  static const beige = Color(0xFFF1E7D7);
  static const fondSombre = Color(0xFF0F1A14);

  static final ThemeData modeClair = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: vert,
      primary: vert,
      secondary: citron,
      tertiary: vertPale,
      surface: creme,
      error: Colors.red
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: creme,
        foregroundColor: vert,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
   
  );
  static final ThemeData modeSombre = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: vert,
      primary: citron,
      onPrimary: vert,
      secondary: vertPale,
      tertiary: beige,
      surface: fondSombre,
      error: Colors.red,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: fondSombre,
        foregroundColor: citron,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
  );

  
}
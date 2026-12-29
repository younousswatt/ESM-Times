import 'package:material_ui/material_ui.dart';

abstract class ThemePerso {
  /// Clair au départ ; l'utilisateur peut passer au sombre.
  static final ValueNotifier<ThemeMode> modeSelection = ValueNotifier(
    ThemeMode.light,
  );

  static void basculerMode(Brightness luminositeActuelle) {
    modeSelection.value = luminositeActuelle == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  static final ThemeData modeClair = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: const Color(0xFF123C2A),
      primary: const Color(0xFF123C2A),
      secondary: const Color(0xFFDCEB9B),
      tertiary: const Color(0xFFDCEADB),
      surface: Colors.white,
      error: Colors.red,
    ),
    scaffoldBackgroundColor: Colors.white,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF123C2A),
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFDCEADB),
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
      surface: Colors.black,
      error: Colors.red,
    ),
    scaffoldBackgroundColor: Colors.black,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black,
      foregroundColor: Color(0xFFDCEB9B),
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.black,
      indicatorColor: Color(0xFF123C2A),
    ),
  );
}

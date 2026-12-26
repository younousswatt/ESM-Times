import 'package:material_ui/material_ui.dart';

abstract class ThemePerso {
  static final ThemeData modeClair = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: Colors.pink,
      primary: Colors.pink,
      secondary: Colors.amber,
      tertiary: Colors.teal,
      error: Colors.red
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
   
  );
  static final ThemeData modeSombre = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: Colors.purple,
      primary: Colors.purple,
      secondary: Colors.deepOrange,
      tertiary: Colors.cyan,
      error: Colors.red,
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
  );

  
}
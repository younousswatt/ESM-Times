import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ESMTimes());
}

class ESMTimes extends StatelessWidget {
  const ESMTimes({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemePerso.modeSelection,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: "ESM'Times",
          initialRoute: Routeur.routeAccueil,
          routes: Routeur.routes,
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemePerso.modeClair,
          darkTheme: ThemePerso.modeSombre,
        );
      },
    );
  }
}

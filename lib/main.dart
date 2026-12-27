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
    return MaterialApp(
      title: "ESM'Times",
      //route initiale
      initialRoute: Routeur.routeAccueil,
      //Toutes les routes de l'application
      routes: Routeur.routes,
      //desactiver le mode debug
      debugShowCheckedModeBanner: false,
      //theme de l'application (clair ou sombre ou suivant le systeme)
      themeMode: ThemeMode.light,
      //mode theme clair
      theme: ThemePerso.modeClair,
      //mode theme sombre
      darkTheme: ThemePerso.modeSombre,
    );
  }
}
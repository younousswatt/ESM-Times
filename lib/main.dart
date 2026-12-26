import 'package:app_boutique_api/utils/routeur.dart';
import 'package:app_boutique_api/utils/theme_perso.dart';
import 'package:material_ui/material_ui.dart';
void main(){
  runApp(const MonApplicationBoutique());
}
class MonApplicationBoutique extends StatelessWidget {
  const MonApplicationBoutique({super.key});

  //le refactoring consiste à extraire le code de la méthode build()
  // dans une autre méthode pour améliorer la lisibilité et la maintenabilité
  // du code. Cela permet de séparer la logique de construction
  // de l'interface utilisateur de la logique de l'application elle-même.
  // En extrayant le code dans une méthode distincte,
  // il devient plus facile de comprendre et de modifier le code,
  // ainsi que de réutiliser cette méthode dans d'autres parties 
  //de l'application si nécessaire.

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Boutique',
      //route initiale
      initialRoute: Routeur.routeAccueil,
      //Toutes les routes de l'application
      routes: Routeur.routes,
      //desactiver le mode debug
      debugShowCheckedModeBanner: false,
      //theme de l'application (clair ou sombre ou suivant le systeme)
      themeMode: ThemeMode.system,
      //mode theme clair
      theme: ThemePerso.modeClair,
      //mode theme sombre
      darkTheme: ThemePerso.modeSombre,
    );
  }
}
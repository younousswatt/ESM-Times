import 'package:esmtimes/firebase_options.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AuthService.instance.restaurerSession();
  runApp(const ESMTimes());
}
class ESMTimes extends StatelessWidget {
  const ESMTimes({super.key});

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
    // Reconstruit l'application quand le mode change
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemePerso.modeSelection,
      builder: (context, themeMode, _) {
      return MaterialApp(
        title: "ESM'Times",
        //route initiale
        initialRoute: Routeur.routeAccueil,
        //Toutes les routes de l'application
        routes: Routeur.routes,
        //desactiver le mode debug
        debugShowCheckedModeBanner: false,
        //theme de l'application (clair ou sombre ou suivant le systeme)
        themeMode: themeMode, // clair ou sombre
        //mode theme clair
        theme: ThemePerso.modeClair,
        //mode theme sombre
        darkTheme: ThemePerso.modeSombre,
      );
      },
    );
  }
}
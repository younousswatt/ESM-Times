import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.currentIndex});

  final int currentIndex;

  // Même ordre que les destinations ci-dessous.
  static const _routes = [
    Routeur.routeAccueil,
    Routeur.routeOffres,
    Routeur.routeSuivi,
    Routeur.routeHistorique,
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (i) {
        if (i == currentIndex) return;
        Navigator.pushReplacementNamed(context, _routes[i]);
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.grid_view), label: 'Menu'),
        NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Offres'),
        NavigationDestination(icon: Icon(Icons.schedule), label: 'Suivi'),
        NavigationDestination(icon: Icon(Icons.menu), label: 'Historique'),
      ],
    );
  }
}
import 'package:material_ui/material_ui.dart'; 
import 'package:esmtimes/utils/routeur.dart';

// Barre de navigation en bas de l'écran
class BarreBas extends StatelessWidget {
  final int index; // l'onglet actif
  final VoidCallback? apresRetour; // pour actualiser la page au retour
  const BarreBas({super.key, required this.index, this.apresRetour});


  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      // Onglet actif
      selectedIndex: index,
      // Action lorsqu'on clique sur un onglet
      onDestinationSelected: (i) async {
        if (i == 0) {
          // Retour à l'accueil
          Navigator.pushNamedAndRemoveUntil(
              context, Routeur.routeAccueil, (r) => false);
        } else if (i != index) {
          // Ouverture du panier ou du profil
          await Navigator.pushNamed(
              context, i == 1 ? Routeur.routePanier : Routeur.routeProfil);
          // Actualisation après le retour
          apresRetour?.call();
        }
      },
      // Les différents onglets de navigation
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view),
          label: 'Menu',
        ),
        NavigationDestination(
          icon: Icon(Icons.auto_awesome),
          label: 'Offres',
        ),
        NavigationDestination(
          icon: Icon(Icons.access_time),
          label: 'Suivi',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long),
          label: 'Historique',
        ),     
      ],
    );
  }
}
import 'package:app_boutique_api/utils/routeur.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

class DrawerPerso extends StatelessWidget {
  const DrawerPerso({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
           DrawerHeader(
            child: Row(
              children: [Text("Menu de navigation")],
            )
          ),
          ListTile(
            title:  Text('Accueil'),
            onTap: () {
              debugPrint("Navigation vers la page d'accueil");
              Navigator.pushNamedAndRemoveUntil(context,
               Routeur.routeAccueil,
               (predicate) => false);//navigation sans retour
            },
          ),
          ListTile(
            title: const Text('Nos Produits'),
            leading: const Icon(Icons.shopping_cart),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              debugPrint("Navigation vers la page des produits");
              Navigator.pushNamedAndRemoveUntil(context, 
              Routeur.routeProduits,
               (predicate) => false);
            },
          ),
          ListTile(
            title: const Text('Contact'),
            onTap: () {
              debugPrint("Navigation vers la page de contact");
              Navigator.pushNamedAndRemoveUntil(context,
               Routeur.routeContact,
               (predicate) => false);
            },
            trailing: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
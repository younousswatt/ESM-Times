import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/widgets/titre_logo.dart';
import 'package:material_ui/material_ui.dart';

class PagePanier extends StatefulWidget {
  const new({super.key});

  @override
  State<PagePanier> createState() => _PagePanierState();
}

class _PagePanierState extends State<PagePanier> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TitreLogo(),
      ),
      //// Affichage des produits du panier
      body: ListView(
        children: [
          // On parcourt les produits du panier
          for (int i=0; i< panier.length; i++)
          ListTile(
            // Nom du produit
            title: Text(panier[i]['nom']),
            // Prix du produit
            subtitle: Text('${panier[i]['prix']} F CFA'),
            // Bouton pour supprimer un produit
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              // On supprime le produit sélectionné
              onPressed: () => setState(() => panier.removeAt(i)),
            )
          )
        ],
      ),
      //Le total en bas de l'écran
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Total: ${total()} F CFA',
          style: const TextStyle(fontSize: 20)
        ),
      ),
    );
  }
}
import 'package:esmtimes/components/passer_commande.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:material_ui/material_ui.dart';

class PagePanier extends StatefulWidget {
  const PagePanier({super.key});

  @override
  State<PagePanier> createState() => _PagePanierState();
}

class _PagePanierState extends State<PagePanier> {
  // Valider la commande, vider le panier, puis ouvrir le suivi
  Future<void> _commander(ModePaiement mode) async {
    final envoyee = await passerCommande(
      context,
      offre: 'Ma commande',
      articles: panier.map((p) => p['nom']).join(', '),
      montantXof: total(),
      modePaiement: mode,
    );
    // En cas d'échec, le panier est gardé pour réessayer.
    if (envoyee) panier.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (panier.isEmpty) const Center(child: Text('Ton panier est vide')),

          // Les produits du panier
          for (int i = 0; i < panier.length; i++)
            ListTile(
              title: Text(panier[i]['nom']),
              subtitle: Text('${panier[i]['prix']} F CFA'),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => setState(() => panier.removeAt(i)),
              ),
            ),

          // Le total et les moyens de paiement
          if (panier.isNotEmpty) ...[
            const Divider(),
            Text('Total : ${total()} F CFA',
                style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            const Text('Choisis ton paiement'),
            for (final mode in ModePaiement.values)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FilledButton(
                  onPressed: () => _commander(mode),
                  child: Text(mode.libelle),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
import 'package:esmtimes/components/passer_commande.dart';
import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:material_ui/material_ui.dart';

class PagePanier extends StatefulWidget {
  const PagePanier({super.key});

  @override
  State<PagePanier> createState() => _PagePanierState();
}

class _PagePanierState extends State<PagePanier> {
  late final _cafeteria = CafeteriaService.instance.cafeteria();

  // Regrouper les produits identiques : nom -> liste des exemplaires
  Map<String, List<Map<String, dynamic>>> grouper() {
    final Map<String, List<Map<String, dynamic>>> groupes = {};
    for (final p in panier) {
      groupes.putIfAbsent(p['nom'] as String, () => []).add(p);
    }
    return groupes;
  }

  // Valider la commande, vider le panier, puis ouvrir le suivi
  Future<void> _commander(ModePaiement mode) async {
    final envoyee = await passerCommande(
      context,
      offre: 'Ma commande',
      // Exemple : "Beignets × 4, Fanta × 1"
      articles: grouper()
          .entries
          .map((g) => '${g.key} × ${g.value.length}')
          .join(', '),
      montantXof: total(),
      modePaiement: mode,
    );
    // En cas d'échec, le panier est gardé pour réessayer.
    if (envoyee) panier.clear();
  }

  // Les paiements que la cafétéria accepte en ce moment
  Widget _paiements(Cafeteria cafeteria) {
    if (!cafeteria.ouverte) {
      return const Text(
        'La cafétéria est fermée. Ton panier est gardé pour plus tard.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Choisis ton paiement'),
        for (final mode in ModePaiement.values)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton(
              onPressed: cafeteria.accepte(mode)
                  ? () => _commander(mode)
                  : null,
              child: Text(
                cafeteria.accepte(mode)
                    ? mode.libelle
                    : '${mode.libelle} (pas disponible)',
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (panier.isEmpty) const Center(child: Text('Ton panier est vide')),

          // Une seule ligne par produit, avec sa quantité
          for (final g in grouper().values)
            ListTile(
              title: Text('${g.first['nom']} × ${g.length}'),
              subtitle: Text('${(g.first['prix'] as int) * g.length} F CFA'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Retirer un',
                    icon: const Icon(Icons.remove),
                    onPressed: () => setState(
                        () => panier.removeAt(panier.lastIndexOf(g.last))),
                  ),
                  IconButton(
                    tooltip: 'Ajouter un',
                    icon: const Icon(Icons.add),
                    onPressed: () => setState(() => panier.add(g.first)),
                  ),
                ],
              ),
            ),

          // Le total et les moyens de paiement
          if (panier.isNotEmpty) ...[
            const Divider(),
            Text('Total : ${total()} F CFA',
                style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            StreamBuilder<Cafeteria>(
              stream: _cafeteria,
              builder: (context, etat) =>
                  _paiements(etat.data ?? const Cafeteria()),
            ),
          ],
        ],
      ),
    );
  }
}
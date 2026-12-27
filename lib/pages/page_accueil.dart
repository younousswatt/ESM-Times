import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/components/drawer_perso.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/services/api_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/widgets/titre_logo.dart';
import 'package:esmtimes/widgets/barre_bas.dart';

class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  List produits = []; // la liste des produits, vide au début
  String choix = 'Tous'; // la catégorie choisie

  // Exécuté une seule fois, à l'ouverture de la page
  @override
  void initState() {
    super.initState();
    chargerProduits();
  }

  // Lire les produits sur GitHub
  void chargerProduits() async {
    final data = await ApiServices().fetchData(
        'https://raw.githubusercontent.com/younousswatt/ESM-Times/main/api/produits.json');
    if (data is List) {
      setState(() {
        produits = data; // on redessine avec les produits
      });
    }
  }

  // Dessine la page
  @override
  Widget build(BuildContext context) {
    // Les catégories, sans doublons
    final categories = {
      'Tous', 
      for (final p in produits) p['categorie']};
    // Les produits de la catégorie choisie
    final visibles =
        produits.where((p) => choix == 'Tous' || p['categorie'] == choix);

    return Scaffold(
      endDrawer: DrawerPerso(), // menu à droite
      // Barre du haut
      appBar: AppBar(
        title: const TitreLogo(), // logo et nom
        actions: [
          // Icône profil
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () =>
                Navigator.pushNamed(context, Routeur.routeProfil),
          ),
          const EndDrawerButton(), // icône du menu
        ],
      ),
      bottomNavigationBar: const BarreBas(index: 0), // barre du bas
      // Bouton du panier avec le nombre d'articles
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.shopping_cart),
        label: Text('${panier.length}'),
        onPressed: () async {
          await Navigator.pushNamed(
            context, 
            Routeur.routePanier);
          setState(() {}); // actualiser le compteur au retour
        },
      ),
      // Le contenu, qu'on peut faire défiler
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          // La bannière verte
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF123C2A),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'PAUSE DE 10 H\nMoins de file,\nplus de pause.',
              style: TextStyle(
                color: Colors.white, 
              fontSize: 22),
            ),
          ),
          const SizedBox(height: 16), // un espace

          const Text(
            'À la carte', 
          style: TextStyle(fontSize: 22)),
          const SizedBox(height: 8),

          // Les boutons des catégories
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in categories)
                ChoiceChip(
                  label: Text('$c'),
                  selected: choix == c,
                  onSelected: (_) => setState(() => choix = '$c'),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Une boîte pour chaque produit
          for (final p in visibles)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFDCEADB)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(Icons.fastfood),
                title: Text(p['nom']),
                subtitle: Text('${p['prix']} F CFA'),
                // Ajouter au panier
                trailing: IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () => setState(
                      () => panier.add(Map<String, dynamic>.from(p))),
                ),
              ),
            ),

          // Le message du bas
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFF1E7D7),
            child: const Text('Retrait express au comptoir de la cafétéria'),
          ),
        ],
      ),
    );
  }
}
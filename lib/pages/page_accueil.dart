import 'package:esmtimes/models/panier.dart';
import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/components/drawer_perso.dart';
import 'package:esmtimes/services/api_service.dart'; 
import 'package:esmtimes/widgets/titre_logo.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/widgets/barre_bas.dart';



class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  // On demande la liste des produits une seule fois.
  // "Future" : la réponse arrivera un peu plus tard.
  late final Future produits = ApiServices().fetchData('https://raw.githubusercontent.com/younousswatt/ESM-Times/main/api/produits.json');
  
  // La catégorie choisie par l'étudiant
  String choix = 'Tous';

  //Build dessine la page
   @override
  Widget build(BuildContext context) {
    // Scaffold : la structure de la page 
    return Scaffold(
      endDrawer: DrawerPerso(), // menu à droite
      appBar: AppBar(
        title: const TitreLogo(), // Icône profil
        actions: [
        IconButton(
          icon: const Icon(Icons.person),
          onPressed: () => Navigator.pushNamed(context, Routeur.routeProfil),
        ),
        // Icône du menu (ouvre le endDrawer)
        const EndDrawerButton(),
      ], // barre du haut
      ),
      bottomNavigationBar: const BarreBas(index: 0), // barre du bas
      // Bouton flottant : affiche le nombre d'articles
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.shopping_cart),
        label: Text('${panier.length}'),
        onPressed: () async {
          // On ouvre le panier et on attend le retour
          await Navigator.pushNamed(
            context, 
            Routeur.routePanier
          );
          setState(() {}); // on actualise le compteur
        },
      ),

      // FutureBuilder : affiche selon l'état de la réponse
      body: FutureBuilder(
        future: produits,
        builder: (context, snapshot) {
          // 1. On attend encore : roue de chargement
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Ce qu'on a reçu n'est pas une liste : erreur
          final liste = snapshot.data;
          if (liste is! List) {
            return const Center(child: Text('Erreur de chargement'));
          }
          // 3. Les catégories, sans doublons
          final categories = {'Tous', for (final p in liste) p['categorie']};

          // Les produits de la catégorie choisie
          final visibles = liste
              .where((p) => choix == 'Tous' || p['categorie'] == choix);

          // ListView : un contenu qu'on peut faire défiler
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              // Le message d'accueil
              Text('Moins de file, plus de pause.',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12), // un espace

              // Les boutons des catégories
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in categories)
                  ChoiceChip(
                    label: Text('$c'),
                    selected: choix == c,
                    // setState redessine la page avec le nouveau choix
                    onSelected: (_) => setState(() => choix = '$c'),
                  ),
              ]),
              const SizedBox(height: 12),

              // Une carte pour chaque produit
              for (final p in visibles)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.fastfood), // à gauche
                    title: Text(p['nom']),
                    subtitle: Text('${p['prix']} F CFA'),
                    // À droite : ajouter au panier
                    trailing: IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () => setState(() =>
                          panier.add(Map<String, dynamic>.from(p))),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
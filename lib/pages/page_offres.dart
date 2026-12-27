import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/services/api_service.dart';
import 'package:esmtimes/widgets/titre_logo.dart';
import 'package:esmtimes/widgets/barre_bas.dart';

class PageOffres extends StatefulWidget {
  const PageOffres({super.key});

  @override
  State<PageOffres> createState() => _PageOffresState();
}

class _PageOffresState extends State<PageOffres> {
  List produits = []; // Liste des produits

  @override
  void initState() {
    super.initState();
    chargerProduits(); // Chargement des produits à l'ouverture
  }

  // Récupérer les produits depuis GitHub
  void chargerProduits() async {
    final data = await ApiServices().fetchData(
        'https://raw.githubusercontent.com/younousswatt/ESM-Times/main/api/produits.json');

    // Vérifier si les données reçues sont une liste
    if (data is List) {
      setState(() => produits = data);
    }
  }

  // Une carte comme dans la maquette
  Widget carte(p) {
    const vert = Color(0xFF123C2A);
    return Card(
      clipBehavior: Clip.antiAlias, // coins arrondis pour la photo
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // texte à gauche
        children: [
          // La photo prend la place libre
          Expanded(
            child: Image.asset(
              'assets/images/${p['image']}',
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => const Center(
                    child: Icon(
                      Icons.fastfood, 
                      size: 48)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p['nom'], 
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis, // si trop long
                    style: const TextStyle(
                      fontWeight: FontWeight.bold)
                    ),
                // Le prix à gauche, le bouton + à droite
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${p['prix']} F CFA',
                        style: const TextStyle(
                            color: vert, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.add),
                      onPressed: () =>
                          panier.add(Map<String, dynamic>.from(p)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

    // Le titre d'une catégorie
  Widget titreCategorie(String nom) {
    const vert = Color(0xFF123C2A);
    // Une icône pour chaque catégorie
    const icones = {
      'Pains': Icons.lunch_dining,
      'Viennoiseries': Icons.bakery_dining,
      'Boissons': Icons.local_drink,
      'Biscuits': Icons.cookie,
      'Douceurs': Icons.icecream,
    };
    // Combien de produits dans cette catégorie
    final nombre = produits.where((p) => p['categorie'] == nom).length;

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFDCEADB), // vert pâle
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icones[nom] ?? Icons.fastfood, 
          color: vert
          ),
          const SizedBox(width: 10),
          // Expanded pousse le nombre vers la droite
          Expanded(
            child: Text(nom,
                style: const TextStyle(
                    color: vert,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
          ),
          Text(
            '$nombre produits', 
            style: const TextStyle(color: vert)),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    // Récupérer les catégories sans répétition
    final categories = {for (final p in produits) p['categorie']};

    return Scaffold(
      // Barre du haut avec le logo
      appBar: AppBar(title: const TitreLogo()),

      // Barre de navigation avec l'onglet Offres sélectionné
      bottomNavigationBar: const BarreBas(index: 1),

      // Affichage des produits dans une liste
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Afficher chaque catégorie et ses produits
          for (final c in categories) ...[
            titreCategorie('$c'),

            // Afficher les produits sous forme de grille
            GridView.extent(
              maxCrossAxisExtent: 200, // largeur maximale d'une carte
              childAspectRatio: 0.8, // Donner plus de hauteur aux cartes
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // Afficher uniquement les produits de la catégorie actuelle
                for (final p in produits)
                  if (p['categorie'] == c) carte(p),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
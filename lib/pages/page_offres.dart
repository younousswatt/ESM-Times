import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/pages/page_panier.dart';
import 'package:esmtimes/services/api_service.dart';
import 'package:material_ui/material_ui.dart';

class PageOffres extends StatefulWidget {
  const PageOffres({super.key});

  @override
  State<PageOffres> createState() => _PageOffresState();
}

class _PageOffresState extends State<PageOffres> {
  List produits = []; // liste des produits, vide au début
  bool chargement = true; // vrai pendant le chargement
  final champRecherche = TextEditingController(); // le texte tapé
  String categorieChoisie = 'Tout'; // le filtre sélectionné

  @override
  void initState() {
    super.initState();
    chargerProduits(); // à l'ouverture de la page
  }

  @override
  void dispose() {
    champRecherche.dispose(); // libérer la mémoire en quittant la page
    super.dispose();
  }

  // Récupérer les produits depuis notre API
  Future<void> chargerProduits() async {
    setState(() => chargement = true);
    final data = await ApiServices().fetchData(
        'https://raw.githubusercontent.com/younousswatt/ESM-Times/main/api/produits.json');
    if (!mounted) return;
    setState(() {
      if (data is List) produits = data;
      chargement = false; // fini, même en cas d'erreur
    });
  }

  // Ajouter au panier et afficher un petit message
  void ajouter(Map<String, dynamic> produit) {
    setState(() => panier.add(produit));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${produit['nom']} ajouté au panier'),
        duration: const Duration(seconds: 1),
      ));
  }

  // Le panier mène au paiement, puis au suivi
  Future<void> ouvrirPanier() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const PagePanier()),
    );
    if (mounted) setState(() {}); // le panier a pu changer
  }

  // Le titre d'une catégorie
  Widget titreCategorie(String nom, int nombre, ColorScheme couleurs) {
    const icones = {
      'Pains': Icons.lunch_dining,
      'Viennoiseries': Icons.bakery_dining,
      'Boissons': Icons.local_drink,
      'Biscuits': Icons.cookie,
      'Douceurs': Icons.icecream,
    };

    return Container(
      margin: const EdgeInsets.only(top: 18, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: couleurs.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icones[nom] ?? Icons.fastfood,
              color: couleurs.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(nom,
                style: TextStyle(
                    color: couleurs.onSecondaryContainer,
                    fontSize: 19,
                    fontWeight: FontWeight.w800)),
          ),
          Text(nombre == 1 ? '1 produit' : '$nombre produits',
              style: TextStyle(color: couleurs.onSecondaryContainer)),
        ],
      ),
    );
  }

  // Une carte produit : photo, nom, prix et bouton +
  Widget carte(p, ColorScheme couleurs) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: couleurs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: couleurs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Image.asset(
              'assets/images/${p['image']}',
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Center(child: Icon(Icons.fastfood, size: 48)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: Text(p['nom'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: couleurs.primary, fontWeight: FontWeight.w800)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 4, 4),
            child: Row(
              children: [
                Expanded(child: Text('${p['prix']} F CFA')),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  onPressed: () => ajouter(Map<String, dynamic>.from(p)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme; // couleurs du thème
    final categories = {for (final p in produits) p['categorie']};

    // Les produits qui correspondent à la recherche et au filtre
    final texte = champRecherche.text.trim().toLowerCase();
    final resultats = produits.where((p) {
      final bonNom = '${p['nom']}'.toLowerCase().contains(texte);
      final bonneCategorie =
          categorieChoisie == 'Tout' || p['categorie'] == categorieChoisie;
      return bonNom && bonneCategorie;
    }).toList();

    return Scaffold(
      bottomNavigationBar: const NavBar(currentIndex: 1),
      floatingActionButton: panier.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: ouvrirPanier,
              icon: const Icon(Icons.shopping_cart),
              label: Text('Panier · ${panier.length} · ${total()} F CFA'),
            ),
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'CAMPUS'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
                children: [
                  Text('Offres du campus',
                      style: TextStyle(
                          color: couleurs.primary,
                          fontSize: 26,
                          fontWeight: FontWeight.w800)),
                  const Text('Commandez avant la pause.'),
                  const SizedBox(height: 16),
                  // Le petit message
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: couleurs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: couleurs.primary, size: 18),
                        const SizedBox(width: 9),
                        const Expanded(
                            child:
                                Text('Retrait au comptoir pendant la pause.')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // La barre de recherche
                  TextField(
                    controller: champRecherche,
                    onChanged: (_) => setState(() {}), // rafraîchir la liste
                    decoration: InputDecoration(
                      hintText: 'Rechercher un produit',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Les filtres par catégorie
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in ['Tout', ...categories])
                        ChoiceChip(
                          label: Text('$c'),
                          selected: categorieChoisie == c,
                          onSelected: (_) =>
                              setState(() => categorieChoisie = '$c'),
                        ),
                    ],
                  ),

                  // Chargement, erreur ou aucun résultat
                  if (chargement)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (produits.isEmpty)
                    Center(
                      child: FilledButton.icon(
                        onPressed: chargerProduits,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Recharger la carte'),
                      ),
                    )
                  else if (resultats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('Aucun produit trouvé')),
                    ),

                  // Chaque catégorie puis ses cartes
                  for (final c in categories)
                    if (resultats.any((p) => p['categorie'] == c)) ...[
                      titreCategorie(
                          '$c',
                          resultats.where((p) => p['categorie'] == c).length,
                          couleurs),
                      GridView.extent(
                        maxCrossAxisExtent: 200,
                        childAspectRatio: 0.8,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          for (final p in resultats)
                            if (p['categorie'] == c) carte(p, couleurs),
                        ],
                      ),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
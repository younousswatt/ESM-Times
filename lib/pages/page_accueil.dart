import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/services/api_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  // Les catégories rondes
  static const _categories = [
    _Categorie('Tout'),
    _Categorie('Pains', 'sandwich_foie.jpeg'),
    _Categorie('Viennoiseries', 'croissant.jpeg'),
    _Categorie('Boissons', 'bissap.jpeg'),
    _Categorie('Biscuits', 'biscream.jpeg'),
    _Categorie('Douceurs', 'bonbons.jpeg'),
  ];

  // Les produits mis en avant
  static const _nomsFavoris = [
    'Sandwich viande hachée grand',
    'Croissant beurre',
    'Pain au chocolat',
    'Jus de bissap',
  ];

  // static : le panier reste rempli quand on change d'onglet
  static final List<_Produit> _panier = [];

  List<_Produit> _produits = []; // remplie par l'API
  String _categorieActive = 'Tout';

  // Le prix total du panier
  int get _total => _panier.fold(0, (somme, p) => somme + p.prix);

  @override
  void initState() {
    super.initState();
    _chargerProduits(); // à l'ouverture de la page
  }

  // Lire les produits de notre API
  void _chargerProduits() async {
    final data = await ApiServices().fetchData(
        'https://raw.githubusercontent.com/younousswatt/ESM-Times/main/api/produits.json');
    if (data is List && mounted) {
      setState(() {
        // Transformer chaque élément JSON en produit
        _produits = [
          for (final p in data)
            _Produit(p['nom'], p['categorie'], p['prix'], p['image'] ?? ''),
        ];
      });
    }
  }

  // Ajouter un produit au panier
  void _ajouter(_Produit produit) {
    setState(() => _panier.add(produit));
  }

  // La fenêtre du bas : ma commande
  void _ouvrirPanier() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (feuille) => StatefulBuilder(
        builder: (feuille, actualiser) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Ma commande', style: TextStyle(fontSize: 22)),
            for (var i = 0; i < _panier.length; i++)
              ListTile(
                title: Text(_panier[i].nom),
                subtitle: Text('${_panier[i].prix} F CFA'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() => _panier.removeAt(i));
                    actualiser(() {}); // redessiner la fenêtre
                  },
                ),
              ),
            Text('Total : $_total F CFA',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            const Text('Choisis ton paiement (simulation)'),
            for (final mode in ModePaiement.values)
              OutlinedButton(
                onPressed: _panier.isEmpty
                    ? null
                    : () {
                        CommandeService.valider(
                          offre: 'Ma commande',
                          articles: _panier.map((p) => p.nom).join(', '),
                          prix: '$_total F CFA',
                          modePaiement: mode,
                        );
                        setState(_panier.clear);
                        Navigator.pop(feuille);
                        Navigator.pushReplacementNamed(
                            context, Routeur.routeSuivi);
                      },
                child: Text(mode.libelle),
              ),
          ],
        ),
      ),
    );
  }

  // La photo d'un produit, ou une icône si elle manque
  Widget _photo(String image, double taille) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(
        'assets/images/$image',
        width: taille,
        height: taille,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: taille,
          height: taille,
          color: colors.secondaryContainer,
          child:
              Icon(Icons.restaurant, color: colors.onSecondaryContainer),
        ),
      ),
    );
  }

  // Le bouton +
  Widget _boutonPlus(_Produit produit) {
    return IconButton(
      tooltip: 'Ajouter au panier',
      icon: Icon(Icons.add_circle,
          color: Theme.of(context).colorScheme.primary, size: 30),
      onPressed: () => _ajouter(produit),
    );
  }

  // Un titre de section
  Widget _titre(String texte) {
    return Text(
      texte,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
    );
  }

  // La grande bannière avec la photo et le dégradé
  Widget _banniere() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 224,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/sandwich_viande.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: const Color(0xFF123C2A)),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x1A0D2D1F), Color(0xF20D2D1F)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('Cafétéria ESMT',
                      style: TextStyle(
                          color: Color(0xFFDCEB9B),
                          fontWeight: FontWeight.w700)),
                  const Text('Moins de file, plus de pause.',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                        context, Routeur.routeOffres),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFDCEB9B),
                      foregroundColor: const Color(0xFF123C2A),
                    ),
                    child: const Text('Voir les offres'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Un rond de catégorie
  Widget _rond(_Categorie categorie) {
    final colors = Theme.of(context).colorScheme;
    final active = _categorieActive == categorie.nom;
    return InkWell(
      onTap: () => setState(() => _categorieActive = categorie.nom),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 66,
            height: 66,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: active ? colors.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: ClipOval(
              child: categorie.image == null
                  ? Icon(Icons.grid_view_rounded, color: colors.primary)
                  : Image.asset('assets/images/${categorie.image}',
                      fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            categorie.nom,
            style: TextStyle(
              fontSize: 11,
              color: active ? colors.primary : colors.onSurfaceVariant,
              fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Une carte de la liste des favoris
  Widget _carteFavori(_Produit produit) {
    return SizedBox(
      width: 148,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _photo(produit.image, 148),
          const SizedBox(height: 8),
          Text(produit.nom,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Row(
            children: [
              Expanded(child: Text('${produit.prix} F CFA')),
              _boutonPlus(produit),
            ],
          ),
        ],
      ),
    );
  }

  // Une ligne de la carte
  Widget _ligne(_Produit produit) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          _photo(produit.image, 72),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(produit.nom,
                    maxLines: 2,
                    style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w700)),
                Text(produit.categorie,
                    style: TextStyle(color: colors.onSurfaceVariant)),
                Text('${produit.prix} F CFA',
                    style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          _boutonPlus(produit),
        ],
      ),
    );
  }

  // Le rappel de la commande en cours
  Widget _bandeauCommande() {
    return ValueListenableBuilder<Commande?>(
      valueListenable: CommandeService.commandeEnCours,
      builder: (context, commande, _) {
        if (commande == null) return const SizedBox.shrink();
        return Card(
          margin: const EdgeInsets.only(top: 14),
          child: ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text('Commande ${commande.numero}'),
            subtitle: Text(commande.offre),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushReplacementNamed(
                context, Routeur.routeSuivi),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final favoris =
        _produits.where((p) => _nomsFavoris.contains(p.nom)).toList();
    final filtres = _categorieActive == 'Tout'
        ? _produits
        : _produits.where((p) => p.categorie == _categorieActive).toList();

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'CAMPUS'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
                children: [
                  Text('Bonjour · Pause de 10 h',
                      style: TextStyle(color: colors.onSurfaceVariant)),
                  _titre("Qu'est-ce qui te fait envie ?"),
                  const SizedBox(height: 16),
                  _banniere(),
                  _bandeauCommande(),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 94,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final c in _categories)
                          Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: _rond(c),
                          ),
                      ],
                    ),
                  ),
                  if (_produits.isEmpty)
                    const Center(child: CircularProgressIndicator()),
                  if (_categorieActive == 'Tout' && favoris.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _titre('Les favoris'),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 228,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final p in favoris)
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _carteFavori(p),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _titre(_categorieActive == 'Tout'
                      ? 'Toute la carte'
                      : _categorieActive),
                  for (final p in filtres) _ligne(p),
                  const SizedBox(height: 18),
                  const Text(
                    'Retrait au comptoir pendant la pause · ESMT Dakar',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // Le bouton panier apparaît dès qu'on ajoute un produit
      floatingActionButton: _panier.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _ouvrirPanier,
              icon: const Icon(Icons.shopping_cart),
              label: Text('${_panier.length} · $_total F CFA'),
            ),
      bottomNavigationBar: const NavBar(currentIndex: 0),
    );
  }
}

class _Categorie {
  const _Categorie(this.nom, [this.image]);

  final String nom;
  final String? image;
}

class _Produit {
  const _Produit(this.nom, this.categorie, this.prix, this.image);

  final String nom;
  final String categorie;
  final int prix;
  final String image;
}
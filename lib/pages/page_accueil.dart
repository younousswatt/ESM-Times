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
  static const _vertForet = Color(0xFF123C2A);
  static const _vertLime = Color(0xFFDCEB9B);
  static const _vertMenthe = Color(0xFFDCEADB);
  static const _fondCreme = Color(0xFFFCFBF6);
  static const _beigeDoux = Color(0xFFF1ECE2);
  static const _bordureDouce = Color(0xFFE6E1D6);

  static const _produitsVedettes = [
    'Sandwich viande hachée grand',
    'Croissant beurre',
    'Jus de bissap',
    'Pain au chocolat',
  ];

  static const _sousTitres = {
    'Sandwich viande hachée grand': 'Viande hachée, crudités',
    'Sandwich viande hachée petit': 'Viande hachée, format léger',
    'Sandwich foie grand': 'Foie sauté, oignons, poivron',
    'Sandwich foie petit': 'Foie sauté, format léger',
    'Sandwich petit pois': 'Petits pois cuisinés, pain chaud',
    'Sandwich macaroni': 'Macaroni épicé, baguette',
    'Pain omelette': 'Omelette baveuse, pain frais',
    'Croissant beurre': 'Pur beurre, feuilleté',
    'Pain au chocolat': 'Pâte feuilletée, chocolat',
    'Beignets': 'Dorés, moelleux, du jour',
    'Jus de bissap': 'Hibiscus, servi frais',
    'Biscream': 'Biscuit fourré cacao',
    'Ikram': 'Biscuit croquant classique',
    'Bonbons': 'Assortiment fruité',
    'Chewing-gums': 'Fraîcheur menthe',
  };

  static const _filtres = [
    'Tout',
    'Pains',
    'Viennoiseries',
    'Boissons',
    'Biscuits',
    'Douceurs',
  ];

  // static : le panier regroupé par produit reste rempli quand on change d'onglet
  static final Map<String, _LignePanier> _panier = {};

  List<_Produit> _produits = [];
  bool _chargement = true;
  bool _erreur = false;
  bool _afficherTout = false;
  String _categorieActive = 'Tout';

  int get _nbArticles =>
      _panier.values.fold(0, (somme, ligne) => somme + ligne.quantite);

  int get _total => _panier.values.fold(
    0,
    (somme, ligne) => somme + ligne.produit.prix * ligne.quantite,
  );

  @override
  void initState() {
    super.initState();
    _chargerProduits();
  }

  Future<void> _chargerProduits() async {
    setState(() {
      _chargement = true;
      _erreur = false;
    });

    final data = await ApiServices().fetchData(
      'https://raw.githubusercontent.com/younousswatt/ESM-Times/ma-modif/api/produits.json',
    );
    if (!mounted) return;

    if (data is List) {
      setState(() {
        _produits = [
          for (final p in data)
            _Produit(
              nom: p['nom'] as String,
              categorie: p['categorie'] as String,
              prix: (p['prix'] as num).toInt(),
              image: (p['image'] as String?) ?? '',
            ),
        ];
        _chargement = false;
      });
    } else {
      setState(() {
        _erreur = true;
        _chargement = false;
      });
    }
  }

  void _ajouter(_Produit produit) {
    setState(() {
      final existante = _panier[produit.nom];
      if (existante != null) {
        _panier[produit.nom] = existante.copier(existante.quantite + 1);
      } else {
        _panier[produit.nom] = _LignePanier(produit: produit, quantite: 1);
      }
    });
  }

  void _retirer(String nomProduit) {
    setState(() {
      final existante = _panier[nomProduit];
      if (existante == null) return;
      if (existante.quantite <= 1) {
        _panier.remove(nomProduit);
      } else {
        _panier[nomProduit] = existante.copier(existante.quantite - 1);
      }
    });
  }

  int _quantite(String nomProduit) => _panier[nomProduit]?.quantite ?? 0;

  List<_Produit> get _produitsAffiches {
    if (!_afficherTout && _categorieActive == 'Tout') {
      final selection = <_Produit>[];
      for (final nom in _produitsVedettes) {
        for (final p in _produits) {
          if (p.nom == nom) {
            selection.add(p);
            break;
          }
        }
      }
      return selection.isNotEmpty ? selection : _produits.take(4).toList();
    }
    if (_categorieActive == 'Tout') return _produits;
    return _produits.where((p) => p.categorie == _categorieActive).toList();
  }

  void _ouvrirPanier() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (feuille) => _FeuillePanier(
        lignes: _panier,
        onAjouter: _ajouter,
        onRetirer: _retirer,
        onVider: () => setState(_panier.clear),
        onValider: (mode) {
          final resume = _panier.values
              .map(
                (l) => l.quantite > 1
                    ? '${l.quantite}× ${l.produit.nom}'
                    : l.produit.nom,
              )
              .join(', ');
          CommandeService.valider(
            offre: 'Ma commande',
            articles: resume,
            prix: _formaterPrix(_total),
            modePaiement: mode,
          );
          setState(_panier.clear);
          Navigator.pop(feuille);
          Navigator.pushReplacementNamed(context, Routeur.routeSuivi);
        },
      ),
    );
  }

  Widget _banniere(BuildContext context) {
    return Material(
      color: _vertForet,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushReplacementNamed(context, Routeur.routeOffres),
        child: SizedBox(
          height: 196,
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _vertLime,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'PAUSE DE 10 H',
                          style: TextStyle(
                            color: _vertForet,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'Moins de file,\nplus de pause.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          height: 1.08,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Commandez avant la pause et récupérez au comptoir.',
                        maxLines: 2,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: SizedBox.expand(
                  child: Image.asset(
                    'assets/images/sandwich_viande.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFF1B4A35),
                      child: const Icon(
                        Icons.lunch_dining,
                        color: _vertLime,
                        size: 52,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bandeauCommande(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Commande?>(
      valueListenable: CommandeService.commandeEnCours,
      builder: (context, commande, _) {
        if (commande == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Material(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.pushReplacementNamed(
                context,
                Routeur.routeSuivi,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: colors.onSecondaryContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Commande ${commande.numero} · ${commande.offre}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            commande.paiementMobile
                                ? 'Paiement ${commande.modePaiement.libelle} à finaliser'
                                : 'Confirmée · À récupérer au comptoir',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSecondaryContainer.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: colors.onSecondaryContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _carteProduit(BuildContext context, _Produit produit) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final qte = _quantite(produit.nom);
    final nomCourt = produit.nom == 'Sandwich viande hachée grand'
        ? 'Sandwich viande'
        : produit.nom;
    final sousTitre = _sousTitres[produit.nom] ?? produit.categorie;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDark ? colors.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? colors.outlineVariant : _bordureDouce,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Image.asset(
                'assets/images/${produit.image}',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: colors.secondaryContainer,
                  child: Icon(
                    Icons.restaurant,
                    color: colors.onSecondaryContainer,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nomCourt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sousTitre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formaterPrix(produit.prix),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      _BoutonAjout(
                        quantite: qte,
                        onAjouter: () => _ajouter(produit),
                        onRetirer: () => _retirer(produit.nom),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fond = isDark ? colors.surface : _fondCreme;
    final fondBadge = isDark ? colors.surfaceContainerLow : _beigeDoux;
    final affiches = _produitsAffiches;

    return Scaffold(
      backgroundColor: fond,
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'CAMPUS'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  10,
                  20,
                  _nbArticles > 0 ? 100 : 28,
                ),
                children: [
                  _banniere(context),
                  _bandeauCommande(context),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'À la carte',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      if (!_chargement && !_erreur)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: fondBadge,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${affiches.length} ${affiches.length <= 1 ? 'PRODUIT' : 'PRODUITS'}',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (_afficherTout && !_chargement && !_erreur) ...[
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final cat in _filtres)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: _categorieActive == cat,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setState(() => _categorieActive = cat),
                                backgroundColor: fondBadge,
                                selectedColor: colors.primary,
                                side: BorderSide.none,
                                labelStyle: TextStyle(
                                  color: _categorieActive == cat
                                      ? colors.onPrimary
                                      : colors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (_chargement)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_erreur)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: fondBadge,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Impossible de charger la carte.',
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Vérifie ta connexion puis réessaie.',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _chargerProduits,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    GridView.builder(
                      itemCount: affiches.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.78,
                          ),
                      itemBuilder: (context, index) =>
                          _carteProduit(context, affiches[index]),
                    ),
                    if (_produits.length > 4) ...[
                      const SizedBox(height: 16),
                      Center(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _afficherTout = !_afficherTout;
                              if (!_afficherTout) _categorieActive = 'Tout';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primary,
                            backgroundColor: isDark
                                ? colors.surfaceContainerLow
                                : Colors.white,
                            side: BorderSide(
                              color: isDark
                                  ? colors.outlineVariant
                                  : _bordureDouce,
                            ),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            _afficherTout
                                ? 'Afficher la sélection'
                                : 'Voir tous les produits (${_produits.length})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: fondBadge,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          color: colors.onSurfaceVariant,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Retrait express au comptoir de la cafétéria',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _nbArticles == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: _ouvrirPanier,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text(
                'Panier · $_nbArticles · ${_formaterPrix(_total)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
      bottomNavigationBar: const NavBar(currentIndex: 0),
    );
  }
}

class _BoutonAjout extends StatelessWidget {
  const _BoutonAjout({
    required this.quantite,
    required this.onAjouter,
    required this.onRetirer,
  });

  final int quantite;
  final VoidCallback onAjouter;
  final VoidCallback onRetirer;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (quantite == 0) {
      return Material(
        color: isDark ? colors.secondaryContainer : const Color(0xFFDCEADB),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onAjouter,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              Icons.add,
              size: 19,
              color: isDark ? colors.onSecondaryContainer : const Color(0xFF123C2A),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onRetirer,
            child: SizedBox(
              width: 26,
              height: 26,
              child: Icon(Icons.remove, size: 15, color: colors.onPrimary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '$quantite',
              style: TextStyle(
                color: colors.onPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onAjouter,
            child: SizedBox(
              width: 26,
              height: 26,
              child: Icon(Icons.add, size: 15, color: colors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeuillePanier extends StatefulWidget {
  const _FeuillePanier({
    required this.lignes,
    required this.onAjouter,
    required this.onRetirer,
    required this.onVider,
    required this.onValider,
  });

  final Map<String, _LignePanier> lignes;
  final ValueChanged<_Produit> onAjouter;
  final ValueChanged<String> onRetirer;
  final VoidCallback onVider;
  final ValueChanged<ModePaiement> onValider;

  @override
  State<_FeuillePanier> createState() => _FeuillePanierState();
}

class _FeuillePanierState extends State<_FeuillePanier> {
  ModePaiement? _modePaiement;

  int get _total => widget.lignes.values.fold(
    0,
    (somme, l) => somme + l.produit.prix * l.quantite,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = widget.lignes.values.toList();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ma commande',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Vider le panier',
                  icon: Icon(Icons.delete_outline, color: colors.error),
                  onPressed: () {
                    widget.onVider();
                    setState(() {});
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'Ton panier est vide.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: colors.outlineVariant),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/images/${items[i].produit.image}',
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 48,
                                height: 48,
                                color: colors.secondaryContainer,
                                child: const Icon(Icons.restaurant),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  items[i].produit.nom,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  _formaterPrix(
                                    items[i].produit.prix * items[i].quantite,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _BoutonAjout(
                            quantite: items[i].quantite,
                            onAjouter: () {
                              widget.onAjouter(items[i].produit);
                              setState(() {});
                            },
                            onRetirer: () {
                              widget.onRetirer(items[i].produit.nom);
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    ),
                    if (i < items.length - 1)
                      Divider(height: 1, color: colors.outlineVariant),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _formaterPrix(_total),
                    style: TextStyle(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Mode de paiement',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup<ModePaiement>(
              groupValue: _modePaiement,
              onChanged: (mode) => setState(() => _modePaiement = mode),
              child: Column(
                children: [
                  for (final mode in ModePaiement.values)
                    _OptionPaiement(
                      mode: mode,
                      selectionne: _modePaiement == mode,
                      onTap: () => setState(() => _modePaiement = mode),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _modePaiement == null
                  ? 'Choisis comment régler cette commande.'
                  : _modePaiement == ModePaiement.surPlace
                  ? 'Tu règleras au comptoir au moment du retrait.'
                  : 'Le paiement mobile sera à finaliser après validation.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _modePaiement == null
                    ? null
                    : () => widget.onValider(_modePaiement!),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Valider la commande'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionPaiement extends StatelessWidget {
  const _OptionPaiement({
    required this.mode,
    required this.selectionne,
    required this.onTap,
  });

  final ModePaiement mode;
  final bool selectionne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final description = mode == ModePaiement.surPlace
        ? 'Au comptoir de la cafétéria'
        : 'Paiement mobile';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selectionne ? colors.secondaryContainer : colors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              border: Border.all(
                color: selectionne ? colors.primary : colors.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                if (mode == ModePaiement.wave)
                  Container(
                    width: 64,
                    height: 36,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Image.asset(
                      'assets/images/logo_wave.png',
                      fit: BoxFit.contain,
                    ),
                  )
                else if (mode == ModePaiement.orangeMoney)
                  Container(
                    width: 64,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7900),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'orange',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  )
                else
                  Icon(Icons.storefront_outlined, color: colors.primary),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.libelle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Radio<ModePaiement>(value: mode, activeColor: colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _formaterPrix(int montant) {
  final texte = montant.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < texte.length; i++) {
    final pos = texte.length - i;
    if (i > 0 && pos % 3 == 0) buffer.write(' ');
    buffer.write(texte[i]);
  }
  return '$buffer F CFA';
}

class _Produit {
  const _Produit({
    required this.nom,
    required this.categorie,
    required this.prix,
    required this.image,
  });

  final String nom;
  final String categorie;
  final int prix;
  final String image;
}

class _LignePanier {
  const _LignePanier({required this.produit, required this.quantite});

  final _Produit produit;
  final int quantite;

  _LignePanier copier(int nouvelleQuantite) =>
      _LignePanier(produit: produit, quantite: nouvelleQuantite);
}
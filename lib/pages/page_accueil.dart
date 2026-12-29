import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/pages/page_panier.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/utils/routeur.dart';

class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  // Les produits mis en avant sur l'accueil, avec leur sous-titre.
  static const _vedettes = {
    'Sandwich viande hachée grand': 'Viande hachée, crudités',
    'Croissant beurre': 'Pur beurre, feuilleté',
    'Jus de bissap': 'Hibiscus, servi frais',
    'Pain au chocolat': 'Pâte feuilletée, chocolat',
  };

  List<Map<String, dynamic>> _produits = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerProduits();
  }

  Future<void> _chargerProduits() async {
    setState(() => _chargement = true);

    final data = await CafeteriaService.instance.chargerMenu();
    if (!mounted) return;

    setState(() {
      final menu = [
        if (data is List)
          for (final p in data) Map<String, dynamic>.from(p),
      ];
      final vedettes = menu.where((p) => _vedettes.containsKey(p['nom']));
      // Si le restaurateur a changé la carte, montrer ses premiers produits.
      _produits = (vedettes.isEmpty ? menu.take(4) : vedettes).toList();
      _chargement = false;
    });
  }

  void _ajouter(Map<String, dynamic> produit) {
    setState(() => panier.add(Map<String, dynamic>.from(produit)));
  }

  Future<void> _ouvrirPanier() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const PagePanier()),
    );
    // Le panier a pu changer : on rafraîchit le bouton.
    if (mounted) setState(() {});
  }

  // Le style gras vert, écrit une seule fois
  TextStyle? _gras(TextStyle? base) => base?.copyWith(
    color: Theme.of(context).colorScheme.primary,
    fontWeight: FontWeight.w800,
  );

  // Une photo, avec une icône si elle manque
  Widget _photo(String nom) => Image.asset(
    'assets/images/$nom',
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => const Center(child: Icon(Icons.restaurant)),
  );

  Widget _banniere() {
    final colors = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return Container(
      height: 196,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'PAUSE DE 10 H',
                    style: textes.labelMedium?.copyWith(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Moins de file,\nplus de pause.',
                    style: textes.titleLarge?.copyWith(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Commandez avant la pause et récupérez au comptoir.',
                    maxLines: 2,
                    style: textes.bodySmall?.copyWith(color: colors.onPrimary),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: _photo('sandwich_viande.jpeg'),
          ),
        ],
      ),
    );
  }

  Widget _carte(Map<String, dynamic> produit) {
    final colors = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: _photo(produit['image'] as String),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            produit['nom'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _gras(textes.titleSmall),
          ),
          Text(
            _vedettes[produit['nom']] ?? produit['categorie'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textes.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${produit['prix']} F CFA',
                  style: _gras(textes.labelLarge),
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Ajouter au panier',
                visualDensity: VisualDensity.compact,
                onPressed: () => _ajouter(produit),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'CAMPUS'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
                children: [
                  _banniere(),
                  const SizedBox(height: 24),
                  Text(
                    'À la carte',
                    style: _gras(Theme.of(context).textTheme.headlineSmall),
                  ),
                  const SizedBox(height: 14),
                  if (_chargement)
                    const Center(child: CircularProgressIndicator())
                  else if (_produits.isEmpty)
                    Center(
                      child: FilledButton.icon(
                        onPressed: _chargerProduits,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Recharger la carte'),
                      ),
                    )
                  else
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.7,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [for (final p in _produits) _carte(p)],
                    ),
                                    const SizedBox(height: 20),
                    // Bouton vers la page Offres
                    FilledButton.icon(
                      onPressed: () => Navigator.pushReplacementNamed(
                          context, Routeur.routeOffres),
                      icon: const Icon(Icons.local_offer_outlined),
                      label: const Text('Voir toutes les offres'),
                    ),  
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: panier.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _ouvrirPanier,
              icon: const Icon(Icons.shopping_cart),
              label: Text('Panier · ${panier.length} · ${total()} F CFA'),
            ),
      bottomNavigationBar: const NavBar(currentIndex: 0),
    );
  }
}
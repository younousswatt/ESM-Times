import 'package:esmtimes/components/restaurateur/formulaire_produit.dart';
import 'package:esmtimes/components/restaurateur/mise_en_page.dart';
import 'package:esmtimes/models/produit.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:material_ui/material_ui.dart';

/// Les produits vendus : prix, photo et disponibilité.
class SectionMenu extends StatefulWidget {
  const SectionMenu({super.key, required this.produits});

  final List<Produit> produits;

  @override
  State<SectionMenu> createState() => _SectionMenuState();
}

class _SectionMenuState extends State<SectionMenu> {
  bool _import = false;

  Future<void> _essayer(Future<void> Function() action) async {
    try {
      await action();
    } on ErreurCafeteria catch (e) {
      if (mounted) annoncer(context, e.message);
    }
  }

  Future<void> _importer() async {
    setState(() => _import = true);
    await _essayer(CafeteriaService.instance.importerCarteDeBase);
    if (mounted) setState(() => _import = false);
  }

  Future<void> _ouvrir([Produit? produit]) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FormulaireProduit(produit: produit),
  );

  @override
  Widget build(BuildContext context) {
    final produits = widget.produits;
    final epuises = produits.where((p) => !p.disponible).length;

    return ListeSection(
      children: [
        TitreSection(
          'Mon menu',
          produits.isEmpty
              ? 'Les étudiants voient la carte de base.'
              : 'Produits : ${produits.length}. Épuisés : $epuises.',
        ),
        if (produits.isEmpty) ...[
          const RienAAfficher(
            Icons.restaurant_menu,
            'Importe la carte de base pour pouvoir changer les prix, '
            'les photos et les produits épuisés.',
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const Key('importer-carte'),
            onPressed: _import ? null : _importer,
            icon: const Icon(Icons.download),
            label: Text(_import ? 'Import en cours…' : 'Importer la carte'),
          ),
        ] else ...[
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('ajouter-produit'),
              onPressed: _ouvrir,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un produit'),
            ),
          ),
          for (final categorie in Produit.categories)
            if (produits.where((p) => p.categorie == categorie).toList()
                case final liste when liste.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 10),
                child: Text(
                  categorie,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Grille(
                largeurMin: 300,
                children: [for (final p in liste) _carte(p)],
              ),
            ],
        ],
      ],
    );
  }

  Widget _carte(Produit produit) {
    final couleurs = Theme.of(context).colorScheme;

    return CarteResto(
      key: ValueKey(produit.id),
      marge: 10,
      onTap: () => _ouvrir(produit),
      child: Row(
        children: [
          Opacity(
            opacity: produit.disponible ? 1 : 0.4,
            child: PhotoProduit(produit.image, cote: 64),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produit.nom,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  produit.disponible ? Formats.xof(produit.prixXof) : 'Épuisé',
                  style: TextStyle(
                    color: produit.disponible
                        ? couleurs.primary
                        : couleurs.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            label: '${produit.nom} disponible',
            child: Switch(
              key: Key('disponible-${produit.nom}'),
              value: produit.disponible,
              onChanged: (valeur) => _essayer(
                () => CafeteriaService.instance.changerDisponibilite(
                  produit,
                  valeur,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

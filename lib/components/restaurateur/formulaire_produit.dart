import 'package:esmtimes/components/cadre_auth.dart';
import 'package:esmtimes/components/restaurateur/mise_en_page.dart';
import 'package:esmtimes/models/produit.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class PhotoProduit extends StatelessWidget {
  const PhotoProduit(this.image, {super.key, required this.cote});

  final String image;
  final double cote;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: Image.asset(
      'assets/images/$image',
      width: cote,
      height: cote,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => SizedBox.square(
        dimension: cote,
        child: const Icon(Icons.restaurant),
      ),
    ),
  );
}

/// Ajoute un produit, ou modifie [produit].
class FormulaireProduit extends StatefulWidget {
  const FormulaireProduit({super.key, this.produit});

  final Produit? produit;

  @override
  State<FormulaireProduit> createState() => _FormulaireProduitState();
}

class _FormulaireProduitState extends State<FormulaireProduit> {
  final _formulaire = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.produit?.nom);
  late final _prix = TextEditingController(
    text: widget.produit?.prixXof.toString(),
  );
  late String _categorie =
      widget.produit?.categorie ?? Produit.categories.first;
  late String _image = widget.produit?.image ?? Produit.images.first;
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    _prix.dispose();
    super.dispose();
  }

  Future<void> _executer(Future<void> Function() action) async {
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await action();
      if (mounted) Navigator.pop(context);
    } on ErreurCafeteria catch (e) {
      if (!mounted) return;
      setState(() {
        _enCours = false;
        _erreur = e.message;
      });
    }
  }

  Future<void> _enregistrer() async {
    if (_enCours || !_formulaire.currentState!.validate()) return;
    await _executer(
      () => CafeteriaService.instance.enregistrerProduit(
        Produit(
          id: widget.produit?.id ?? '',
          nom: _nom.text.trim(),
          categorie: _categorie,
          prixXof: int.parse(_prix.text),
          image: _image,
          disponible: widget.produit?.disponible ?? true,
        ),
      ),
    );
  }

  Future<void> _supprimer(Produit produit) async {
    final oui = await confirmer(
      context,
      titre: 'Supprimer ce produit ?',
      message:
          '${produit.nom} disparaîtra du menu. Pour une rupture de stock, '
          'désactive-le plutôt.',
      action: 'Supprimer',
      cle: const Key('confirmer-suppression'),
    );
    if (oui && mounted) {
      await _executer(() => CafeteriaService.instance.supprimerProduit(produit));
    }
  }

  static String? _validerNom(String? valeur) {
    final nom = valeur?.trim() ?? '';
    if (nom.isEmpty) return 'Saisis le nom du produit.';
    if (nom.length > 60) return 'Ce nom est trop long.';
    // « × » et « , » séparent les articles d'une commande.
    if (nom.contains(', ') || nom.contains('×')) {
      return 'Évite les virgules et le signe ×.';
    }
    return null;
  }

  static String? _validerPrix(String? valeur) {
    final prix = int.tryParse(valeur ?? '') ?? 0;
    return prix < 1 || prix > 100000
        ? 'Saisis un prix entre 1 et 100 000.'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final produit = widget.produit;
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        // Le clavier ne cache pas le bouton.
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formulaire,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              produit == null ? 'Nouveau produit' : 'Modifier le produit',
              style: textes.titleLarge?.copyWith(
                color: couleurs.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 18),
            ChampAuth(
              key: const Key('champ-produit'),
              controleur: _nom,
              libelle: 'Nom',
              icone: Icons.restaurant,
              validateur: _validerNom,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('champ-prix'),
              controller: _prix,
              validator: _validerPrix,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Prix en F CFA',
                prefixIcon: const Icon(Icons.payments_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Catégorie', style: textes.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final categorie in Produit.categories)
                  ChoiceChip(
                    label: Text(categorie),
                    selected: categorie == _categorie,
                    onSelected: (_) => setState(() => _categorie = categorie),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Photo', style: textes.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final image in Produit.images) _photo(image)],
            ),
            const SizedBox(height: 20),
            if (_erreur case final erreur?) ...[
              MessageErreur(erreur),
              const SizedBox(height: 14),
            ],
            BoutonAuth(
              key: const Key('enregistrer-produit'),
              libelle: 'Enregistrer',
              enCours: _enCours,
              onPressed: _enregistrer,
            ),
            if (produit != null) ...[
              const SizedBox(height: 8),
              TextButton(
                key: const Key('supprimer-produit'),
                onPressed: _enCours ? null : () => _supprimer(produit),
                style: TextButton.styleFrom(foregroundColor: couleurs.error),
                child: const Text('Supprimer du menu'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _photo(String image) {
    final choisie = image == _image;
    return Semantics(
      button: true,
      selected: choisie,
      label: 'Photo ${image.split('.').first.replaceAll('_', ' ')}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => setState(() => _image = image),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              width: 3,
              color: choisie
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
            ),
          ),
          child: PhotoProduit(image, cote: 52),
        ),
      ),
    );
  }
}

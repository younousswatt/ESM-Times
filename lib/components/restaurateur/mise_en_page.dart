import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Liste défilante d'une section, centrée sur les grands écrans.
class ListeSection extends StatelessWidget {
  const ListeSection({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) => ListView(
      padding: EdgeInsets.symmetric(
        horizontal: max(20, (contraintes.maxWidth - 1080) / 2),
        vertical: 16,
      ),
      children: children,
    ),
  );
}

class TitreSection extends StatelessWidget {
  const TitreSection(this.titre, this.sousTitre, {super.key});

  final String titre;
  final String sousTitre;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: textes.headlineSmall?.copyWith(
              color: couleurs.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sousTitre,
            style: textes.bodyMedium?.copyWith(
              color: couleurs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte blanche (ou noire) posée sur le fond teinté de l'espace.
class CarteResto extends StatelessWidget {
  const CarteResto({
    super.key,
    this.titre,
    required this.child,
    this.onTap,
    this.fond,
    this.marge = 18,
  });

  final String? titre;
  final Widget child;
  final VoidCallback? onTap;
  final Color? fond;
  final double marge;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Material(
      color: fond ?? couleurs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: fond == null
            ? BorderSide(color: couleurs.outlineVariant)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(marge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (titre case final titre?) ...[
                Text(
                  titre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: couleurs.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Autant de colonnes que la largeur le permet.
class Grille extends StatelessWidget {
  const Grille({
    super.key,
    required this.largeurMin,
    this.remplir = false,
    required this.children,
  });

  final double largeurMin;

  /// Élargit les enfants pour ne pas laisser de colonne vide.
  final bool remplir;
  final List<Widget> children;

  static const _ecart = 12.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) {
      final largeur = contraintes.maxWidth;
      final possibles = max(1, (largeur + _ecart) ~/ (largeurMin + _ecart));
      final colonnes = remplir ? min(possibles, children.length) : possibles;
      return Wrap(
        spacing: _ecart,
        runSpacing: _ecart,
        children: [
          for (final enfant in children)
            SizedBox(
              key: enfant.key,
              // Arrondi vers le bas : sinon la dernière colonne déborde.
              width: ((largeur - _ecart * (colonnes - 1)) / colonnes)
                  .floorToDouble(),
              child: enfant,
            ),
        ],
      );
    },
  );
}

class RienAAfficher extends StatelessWidget {
  const RienAAfficher(this.icone, this.message, {super.key});

  final IconData icone;
  final String message;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return CarteResto(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icone, size: 38, color: couleurs.primary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: couleurs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Remplace le message affiché en bas de l'écran.
void annoncer(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

/// Question à deux réponses ; `true` si [action] est choisie.
Future<bool> confirmer(
  BuildContext context, {
  required String titre,
  required String message,
  required String action,
  required Key cle,
  String refus = 'Garder',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titre),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(refus),
          ),
          FilledButton(
            key: cle,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

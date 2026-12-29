import 'package:esmtimes/components/restaurateur/graphique_ventes.dart';
import 'package:esmtimes/components/restaurateur/mise_en_page.dart';
import 'package:esmtimes/models/bilan.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:material_ui/material_ui.dart';

/// L'argent encaissé et ce qui se vend le mieux.
class SectionVentes extends StatefulWidget {
  const SectionVentes({super.key, required this.commandes});

  /// Commandes des 30 derniers jours.
  final List<Commande> commandes;

  @override
  State<SectionVentes> createState() => _SectionVentesState();
}

class _SectionVentesState extends State<SectionVentes> {
  Periode _periode = Periode.semaine;

  @override
  Widget build(BuildContext context) {
    final bilan = Bilan(widget.commandes, _periode, DateTime.now());
    final annulees = bilan.commandes
        .where((c) => c.statut == StatutCommande.annulee)
        .length;
    final remboursements = bilan.commandes.where((c) => c.aRembourser).toList();

    return ListeSection(
      children: [
        const TitreSection(
          'Mes ventes',
          'Commandes récupérées ou déjà payées par téléphone.',
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final periode in Periode.values)
              ChoiceChip(
                key: Key('periode-${periode.name}'),
                label: Text(periode.libelle),
                selected: periode == _periode,
                onSelected: (_) => setState(() => _periode = periode),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _resume(bilan, annulees),
        const SizedBox(height: 12),
        CarteResto(
          titre: _periode == Periode.jour
              ? 'Encaissé par heure'
              : 'Encaissé par jour',
          child: bilan.totalXof == 0
              ? const Text('Aucune vente sur cette période.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GraphiqueVentes(tranches: bilan.tranches),
                    _depliant('Voir les chiffres', [
                      for (final t in bilan.tranches.reversed)
                        if (t.montantXof > 0)
                          _ligne(t.detail, Formats.xof(t.montantXof)),
                    ]),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        if (bilan.totalXof > 0) ...[
          Grille(
            largeurMin: 300,
            children: [
              CarteResto(
                titre: 'Les plus vendus',
                child: _barres([
                  for (final (nom, quantite) in bilan.meilleursProduits)
                    (nom, '$quantite', quantite),
                ]),
              ),
              CarteResto(
                titre: 'Moyens de paiement',
                child: _barres([
                  for (final mode in ModePaiement.values)
                    (
                      mode.libelle,
                      Formats.xof(bilan.totalPar(mode)),
                      bilan.totalPar(mode),
                    ),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (remboursements.isNotEmpty) ...[
          CarteResto(
            titre: 'Remboursements à vérifier',
            child: Column(
              children: [
                for (final c in remboursements)
                  _ligne(
                    '${c.nomEtudiant}, ${c.modePaiement.libelle}'
                    '${c.referencePaiement == null ? '' : ' ${c.referencePaiement}'}',
                    Formats.xof(c.montantXof),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (bilan.commandes.isNotEmpty)
          CarteResto(
            marge: 8,
            child: _depliant(
              'Toutes les commandes (${bilan.commandes.length})',
              [
                // Au-delà, la page deviendrait trop lourde.
                for (final c in bilan.commandes.take(100))
                  _ligne(
                    '${c.reference}, ${c.nomEtudiant}\n'
                    '${Formats.moment(c.creeLe)}, ${c.statut.libelle}',
                    Formats.xof(c.montantXof),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _resume(Bilan bilan, int annulees) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    Widget detail(String valeur, String libelle) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valeur,
          style: textes.titleMedium?.copyWith(
            color: couleurs.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          libelle,
          style: textes.bodySmall?.copyWith(color: couleurs.onPrimary),
        ),
      ],
    );

    return CarteResto(
      fond: couleurs.primary,
      marge: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Encaissé', style: TextStyle(color: couleurs.onPrimary)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Formats.xof(bilan.totalXof),
              key: const Key('total-encaisse'),
              style: textes.displaySmall?.copyWith(
                color: couleurs.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 32,
            runSpacing: 12,
            children: [
              detail('${bilan.encaissees.length}', 'Ventes'),
              detail(Formats.xof(bilan.panierMoyenXof), 'Panier moyen'),
              detail('$annulees', 'Annulées'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _depliant(String titre, List<Widget> lignes) => ExpansionTile(
    title: Text(titre),
    shape: const Border(),
    tilePadding: const EdgeInsets.symmetric(horizontal: 8),
    childrenPadding: const EdgeInsets.symmetric(horizontal: 8),
    children: lignes,
  );

  Widget _ligne(String libelle, String valeur) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(libelle)),
        const SizedBox(width: 12),
        Text(valeur, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );

  /// Libellé, valeur écrite et barre proportionnelle à la plus grande.
  Widget _barres(List<(String, String, int)> lignes) {
    final couleurs = Theme.of(context).colorScheme;
    final maximum = lignes.fold(1, (m, l) => l.$3 > m ? l.$3 : m);

    return Column(
      children: [
        for (final (libelle, valeur, quantite) in lignes) ...[
          _ligne(libelle, valeur),
          LinearProgressIndicator(
            value: quantite / maximum,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: couleurs.primary,
            backgroundColor: couleurs.surfaceContainerHigh,
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

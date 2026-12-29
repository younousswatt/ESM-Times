import 'package:esmtimes/components/restaurateur/filtre_commandes.dart';
import 'package:esmtimes/components/restaurateur/mise_en_page.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:material_ui/material_ui.dart';

/// Les commandes reçues, étape par étape.
class SectionCommandes extends StatefulWidget {
  const SectionCommandes({
    super.key,
    required this.commandes,
    required this.filtre,
    required this.onFiltre,
  });

  final List<Commande> commandes;
  final FiltreCommandes filtre;
  final ValueChanged<FiltreCommandes> onFiltre;

  @override
  State<SectionCommandes> createState() => _SectionCommandesState();
}

class _SectionCommandesState extends State<SectionCommandes> {
  final _recherche = TextEditingController();

  /// Commandes dont la modification est en cours d'envoi.
  final _envois = <String>{};

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  Future<void> _envoyer(Commande commande, Future<void> Function() action) async {
    if (!_envois.add(commande.id)) return;
    setState(() {});
    String? erreur;
    try {
      await action();
    } on ErreurCommande catch (e) {
      erreur = e.message;
    }
    if (!mounted) return;
    setState(() => _envois.remove(commande.id));
    if (erreur != null) annoncer(context, erreur);
  }

  Future<void> _avancer(Commande commande, StatutCommande statut) => _envoyer(
    commande,
    () => CommandeService.instance.changerStatut(commande, statut),
  );

  Future<void> _annuler(Commande commande) async {
    final paye = commande.payee || commande.referencePaiement != null;
    final oui = await confirmer(
      context,
      titre: 'Annuler la commande ?',
      message:
          '${commande.nomEtudiant} verra que sa commande '
          '${commande.reference} est annulée. Ce choix est définitif.'
          '${paye ? ' Pense à rembourser le paiement mobile.' : ''}',
      action: 'Annuler la commande',
      cle: const Key('confirmer-annulation'),
    );
    if (oui && mounted) await _avancer(commande, StatutCommande.annulee);
  }

  Future<void> _confirmerPaiement(Commande commande) async {
    final reference = commande.referencePaiement;
    final oui = await confirmer(
      context,
      titre: 'Argent bien reçu ?',
      message:
          'Vérifie sur ton téléphone ${commande.modePaiement.libelle} que '
          '${Formats.xof(commande.montantXof)} sont arrivés de '
          '${commande.nomEtudiant}. '
          '${reference == null ? 'L’étudiant n’a pas donné de référence.' : 'Référence : $reference.'}',
      action: 'Oui, reçu',
      refus: 'Pas encore',
      cle: const Key('confirmer-paiement'),
    );
    if (oui && mounted) {
      await _envoyer(
        commande,
        () => CommandeService.instance.confirmerPaiement(commande),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cherche = _recherche.text.trim().toLowerCase();
    final visibles = widget.filtre
        .appliquer(widget.commandes)
        .where(
          (c) =>
              c.nomEtudiant.toLowerCase().contains(cherche) ||
              c.reference.toLowerCase().contains(cherche),
        )
        .toList();

    return ListeSection(
      children: [
        const TitreSection(
          'Commandes reçues',
          'Les nouvelles commandes arrivent ici toutes seules.',
        ),
        TextField(
          key: const Key('recherche-commande'),
          controller: _recherche,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Nom ou numéro de commande',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [for (final f in FiltreCommandes.values) _puce(f)],
        ),
        const SizedBox(height: 14),
        if (visibles.isEmpty)
          RienAAfficher(
            Icons.receipt_long_outlined,
            cherche.isEmpty
                ? widget.filtre.messageVide
                : 'Aucune commande trouvée ici.',
          )
        else
          Grille(
            largeurMin: 320,
            children: [
              for (final commande in visibles)
                _CarteCommande(
                  key: ValueKey(commande.id),
                  commande: commande,
                  enCours: _envois.contains(commande.id),
                  onAvancer: (statut) => _avancer(commande, statut),
                  onPaiement: () => _confirmerPaiement(commande),
                  onAnnuler: () => _annuler(commande),
                ),
            ],
          ),
      ],
    );
  }

  Widget _puce(FiltreCommandes filtre) {
    final couleurs = Theme.of(context).colorScheme;
    final active = filtre == widget.filtre;
    final nombre = widget.commandes.where(filtre.accepte).length;

    return ChoiceChip(
      key: Key('filtre-${filtre.name}'),
      label: Text('${filtre.libelle} ($nombre)'),
      selected: active,
      onSelected: (_) => widget.onFiltre(filtre),
      showCheckmark: false,
      backgroundColor: couleurs.surface,
      selectedColor: couleurs.primary,
      side: BorderSide(
        color: active ? couleurs.primary : couleurs.outlineVariant,
      ),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: active ? couleurs.onPrimary : couleurs.primary,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class _CarteCommande extends StatelessWidget {
  const _CarteCommande({
    super.key,
    required this.commande,
    required this.enCours,
    required this.onAvancer,
    required this.onPaiement,
    required this.onAnnuler,
  });

  final Commande commande;
  final bool enCours;
  final ValueChanged<StatutCommande> onAvancer;
  final VoidCallback onPaiement;
  final VoidCallback onAnnuler;

  static String _action(StatutCommande suivant) => switch (suivant) {
    StatutCommande.enPreparation => 'Commencer',
    StatutCommande.prete => 'Marquer prête',
    _ => 'Remise à l’étudiant',
  };

  String get _reglement {
    if (!commande.paiementMobile) return 'À encaisser au comptoir';
    final mode = commande.modePaiement.libelle;
    if (commande.payee) return 'Déjà payée avec $mode';
    final reference = commande.referencePaiement;
    return reference == null
        ? '$mode : l’étudiant n’a pas encore payé'
        : '$mode : vérifier la référence $reference';
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;
    final discret = textes.bodySmall?.copyWith(
      color: couleurs.onSurfaceVariant,
    );
    final statut = commande.statut;
    final suivant = statut.suivant;

    return CarteResto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  commande.nomEtudiant,
                  style: textes.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(Formats.moment(commande.creeLe), style: discret),
            ],
          ),
          Text(commande.reference, style: discret),
          const SizedBox(height: 14),
          for (final (nom, quantite) in commande.lignes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 34,
                    child: Text(
                      '$quantite×',
                      style: textes.titleSmall?.copyWith(
                        color: couleurs.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(child: Text(nom, style: textes.bodyLarge)),
                ],
              ),
            ),
          const Divider(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  statut.estTerminee ? statut.libelle : _reglement,
                  style: discret,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                Formats.xof(commande.montantXof),
                style: textes.titleMedium?.copyWith(
                  color: couleurs.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (!statut.estTerminee) ...[
            const SizedBox(height: 14),
            // Les boutons passent l'un sous l'autre si le texte est agrandi.
            SizedBox(
              width: double.infinity,
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 8,
                children: [
                  if (statut.estAnnulable)
                    TextButton(
                      key: Key('annuler-${commande.reference}'),
                      onPressed: enCours ? null : onAnnuler,
                      style: TextButton.styleFrom(
                        foregroundColor: couleurs.error,
                      ),
                      child: const Text('Annuler'),
                    ),
                  if (statut == StatutCommande.attentePaiement)
                    FilledButton(
                      key: Key('payer-${commande.reference}'),
                      onPressed: enCours ? null : onPaiement,
                      child: const Text('Paiement reçu'),
                    ),
                  if (suivant != null)
                    FilledButton(
                      key: Key('avancer-${commande.reference}'),
                      onPressed: enCours ? null : () => onAvancer(suivant),
                      child: Text(_action(suivant)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

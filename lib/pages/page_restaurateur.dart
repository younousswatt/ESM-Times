import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:material_ui/material_ui.dart';

enum _Filtre {
  aPreparer('À préparer', 'Aucune commande à préparer.'),
  enPreparation('En préparation', 'Aucune commande en préparation.'),
  pretes('Prêtes', 'Aucune commande n’attend son étudiant.'),
  aPayer('Paiement en attente', 'Aucun paiement mobile en attente.'),
  terminees('Terminées', 'Aucune commande terminée aujourd’hui.');

  const _Filtre(this.libelle, this.messageVide);

  final String libelle;
  final String messageVide;

  bool accepte(Commande commande) => switch (this) {
    aPreparer => commande.statut == StatutCommande.confirmee,
    enPreparation => commande.statut == StatutCommande.enPreparation,
    pretes => commande.statut == StatutCommande.prete,
    aPayer => commande.statut == StatutCommande.attentePaiement,
    terminees =>
      commande.statut.estTerminee &&
          Formats.memeJour(commande.creeLe, DateTime.now()),
  };

  /// Les plus anciennes d'abord, sauf pour les commandes terminées.
  List<Commande> appliquer(List<Commande> recentesDAbord) {
    final retenues = recentesDAbord.where(accepte);
    return this == terminees
        ? retenues.toList()
        : retenues.toList().reversed.toList();
  }
}

class PageRestaurateur extends StatefulWidget {
  const PageRestaurateur({super.key});

  @override
  State<PageRestaurateur> createState() => _PageRestaurateurState();
}

class _PageRestaurateurState extends State<PageRestaurateur> {
  late final Stream<List<Commande>> _commandes = CommandeService.instance
      .commandesRecues();
  _Filtre _filtre = _Filtre.aPreparer;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'COMPTOIR'),
            Expanded(
              child: StreamBuilder<List<Commande>>(
                stream: _commandes,
                builder: (context, etat) => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Text(
                      'Commandes reçues',
                      style: textes.headlineSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Les nouvelles commandes arrivent ici toutes seules.',
                      style: textes.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._contenu(etat),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _contenu(AsyncSnapshot<List<Commande>> etat) {
    final colors = Theme.of(context).colorScheme;
    final toutes = etat.data;
    if (etat.hasError) {
      return [
        Text(
          'Impossible de charger les commandes. Vérifie ta connexion.',
          style: TextStyle(color: colors.error),
        ),
      ];
    }
    if (toutes == null) {
      return const [Center(child: CircularProgressIndicator())];
    }

    final commandes = _filtre.appliquer(toutes);
    return [
      Wrap(
        spacing: 8,
        children: [
          for (final filtre in _Filtre.values)
            _puce(filtre, toutes.where(filtre.accepte).length),
        ],
      ),
      const SizedBox(height: 14),
      if (commandes.isEmpty)
        _AucuneCommande(message: _filtre.messageVide)
      else
        for (final commande in commandes)
          Padding(
            key: ValueKey(commande.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: _CarteCommande(commande: commande),
          ),
    ];
  }

  Widget _puce(_Filtre filtre, int nombre) {
    final colors = Theme.of(context).colorScheme;
    final active = filtre == _filtre;

    return ChoiceChip(
      key: Key('filtre-${filtre.name}'),
      label: Text(nombre == 0 ? filtre.libelle : '${filtre.libelle} ($nombre)'),
      selected: active,
      onSelected: (_) => setState(() => _filtre = filtre),
      showCheckmark: false,
      backgroundColor: colors.surface,
      selectedColor: colors.secondaryContainer,
      side: BorderSide(
        color: active ? colors.secondaryContainer : colors.outlineVariant,
      ),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: colors.primary,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class _AucuneCommande extends StatelessWidget {
  const _AucuneCommande({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 38, color: colors.primary),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CarteCommande extends StatelessWidget {
  const _CarteCommande({required this.commande});

  final Commande commande;

  String get _reglement => commande.paiementMobile
      ? '${commande.modePaiement.libelle}, paiement à confirmer'
      : 'À encaisser au comptoir';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;
    final discret = textes.bodySmall?.copyWith(color: colors.onSurfaceVariant);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  commande.reference,
                  style: textes.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(Formats.moment(commande.creeLe), style: discret),
            ],
          ),
          const SizedBox(height: 2),
          Text(commande.nomEtudiant, style: textes.bodyMedium),
          const SizedBox(height: 10),
          Text(
            commande.offre,
            style: textes.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(commande.articles, style: textes.bodyMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  commande.statut.estTerminee
                      ? commande.statut.libelle
                      : _reglement,
                  style: discret,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                Formats.xof(commande.montantXof),
                style: textes.titleSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

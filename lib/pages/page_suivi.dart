import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/components/paiement_mobile.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

class PageSuivi extends StatefulWidget {
  const PageSuivi({super.key});

  @override
  State<PageSuivi> createState() => _PageSuiviState();
}

class _PageSuiviState extends State<PageSuivi> {
  // Créé une seule fois : chaque nouveau flux relirait toutes les commandes.
  late final Stream<List<Commande>> _commandes = CommandeService.instance
      .commandesDe(AuthService.instance.utilisateur.value!.id);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'SUIVI'),
            Expanded(
              child: StreamBuilder<List<Commande>>(
                stream: _commandes,
                builder: (context, etat) => _ContenuSuivi(etat: etat),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const NavBar(currentIndex: 2),
    );
  }
}

class _ContenuSuivi extends StatelessWidget {
  const _ContenuSuivi({required this.etat});

  final AsyncSnapshot<List<Commande>> etat;

  /// Les commandes terminées restent visibles jusqu'à la fin de la journée.
  static bool _aAfficher(Commande commande) =>
      !commande.statut.estTerminee ||
      Formats.memeJour(commande.creeLe, DateTime.now());

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final commandes = etat.data?.where(_aAfficher).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          'Suivi de commande',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        Text(
          'Suis ta pause et récupère-la au bon moment.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant, height: 1.35),
        ),
        const SizedBox(height: 20),
        if (etat.hasError)
          Text(
            'Impossible de charger tes commandes. Vérifie ta connexion.',
            style: TextStyle(color: colors.error),
          )
        else if (commandes == null)
          const Center(child: CircularProgressIndicator())
        else if (commandes.isEmpty)
          _AucuneCommande()
        else ...[
          for (final commande in commandes)
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: _CommandeEnCours(commande: commande),
            ),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, Routeur.routeOffres),
            icon: const Icon(Icons.local_offer_outlined, size: 18),
            label: const Text('Voir les offres du campus'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              minimumSize: const Size.fromHeight(48),
              side: BorderSide(color: colors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AucuneCommande extends StatelessWidget {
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
            'Aucune commande en cours',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Choisis une offre pour réserver ta pause. Tu retrouveras son statut ici.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, Routeur.routeOffres),
            icon: const Icon(Icons.local_offer_outlined),
            label: const Text('Voir les offres'),
          ),
        ],
      ),
    );
  }
}

class _CommandeEnCours extends StatelessWidget {
  const _CommandeEnCours({required this.commande});

  final Commande commande;

  /// Position de l'étape en cours ; au-delà de 3, tout est terminé.
  int get _progression => switch (commande.statut) {
    StatutCommande.attentePaiement || StatutCommande.confirmee => 1,
    StatutCommande.enPreparation => 2,
    StatutCommande.prete => 3,
    StatutCommande.recuperee || StatutCommande.annulee => 4,
  };

  _EtatEtape _etape(int position) => position < _progression
      ? _EtatEtape.terminee
      : position == _progression
      ? _EtatEtape.enCours
      : _EtatEtape.aVenir;

  String _information(String prix) => switch (commande.statut) {
    StatutCommande.annulee =>
      commande.payee || commande.referencePaiement != null
          ? 'Cette commande a été annulée par le comptoir. Si tu as déjà payé, demande ton remboursement au comptoir.'
          : 'Cette commande a été annulée par le comptoir. Tu n’as rien à régler.',
    StatutCommande.recuperee => 'Commande récupérée. Bonne pause !',
    StatutCommande.attentePaiement =>
      commande.referencePaiement == null
          ? 'L’application ne débite rien : c’est toi qui envoies l’argent.'
          : 'Le comptoir vérifie ton paiement. Ta commande sera ensuite préparée.',
    _ when commande.payee => 'Ton paiement de $prix est bien reçu.',
    _ => 'Tu régleras $prix au comptoir au moment du retrait.',
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final paiementMobile = commande.paiementMobile;
    final statut = commande.statut;
    final prix = Formats.xof(commande.montantXof);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'COMMANDE  ·  ${commande.reference}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.35,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statut.libelle.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                commande.offre,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                commande.articles,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSecondaryContainer),
              ),
              const SizedBox(height: 14),
              Divider(
                color: colors.onSecondaryContainer.withValues(alpha: 0.2),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: colors.onSecondaryContainer,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      commande.modePaiement.libelle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    prix,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (statut == StatutCommande.attentePaiement) ...[
          const SizedBox(height: 16),
          PaiementMobile(key: ValueKey(commande.id), commande: commande),
        ],
        if (statut != StatutCommande.annulee) ...[
          const SizedBox(height: 24),
          Text(
            'Avancement',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 15),
          _EtapeSuivi(
            titre: 'Commande enregistrée',
            detail: commande.reference,
            etat: _EtatEtape.terminee,
            derniere: false,
          ),
          _EtapeSuivi(
            titre: statut == StatutCommande.attentePaiement
                ? 'Paiement ${commande.modePaiement.libelle} à finaliser'
                : 'Commande transmise au comptoir',
            detail: commande.payee
                ? 'Paiement ${commande.modePaiement.libelle} reçu.'
                : paiementMobile
                ? 'Le comptoir confirme dès que l’argent est reçu.'
                : 'Paiement sur place au moment du retrait.',
            etat: _etape(1),
            derniere: false,
          ),
          _EtapeSuivi(
            titre: 'En préparation',
            detail: 'Le comptoir prépare ta commande.',
            etat: _etape(2),
            derniere: false,
          ),
          _EtapeSuivi(
            titre: 'Prête au comptoir',
            detail: 'Présente le numéro ${commande.reference} au retrait',
            etat: _etape(3),
            derniere: true,
          ),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: colors.primary, size: 19),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _information(prix),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurface, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _EtatEtape { terminee, enCours, aVenir }

class _EtapeSuivi extends StatelessWidget {
  const _EtapeSuivi({
    required this.titre,
    required this.detail,
    required this.etat,
    required this.derniere,
  });

  final String titre;
  final String detail;
  final _EtatEtape etat;
  final bool derniere;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final active = etat != _EtatEtape.aVenir;
    final icon = switch (etat) {
      _EtatEtape.terminee => Icons.check,
      _EtatEtape.enCours => Icons.restaurant,
      _EtatEtape.aVenir => Icons.storefront_outlined,
    };

    // L'étape grandit si le texte passe à la ligne (grande police, petit écran).
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 76),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 34,
              child: Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: active ? colors.primary : colors.surface,
                      border: Border.all(
                        color: active ? colors.primary : colors.outlineVariant,
                        width: 1.5,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: active ? colors.onPrimary : colors.onSurfaceVariant,
                    ),
                  ),
                  if (!derniere)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        color: etat == _EtatEtape.terminee
                            ? colors.primary
                            : colors.outlineVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1, bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: active ? colors.primary : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

class PageSuivi extends StatelessWidget {
  const PageSuivi({super.key});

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
              child: ValueListenableBuilder<Commande?>(
                valueListenable: CommandeService.commandeEnCours,
                builder: (context, commande, _) =>
                    _ContenuSuivi(commande: commande),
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
  const _ContenuSuivi({required this.commande});

  final Commande? commande;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final commande = this.commande;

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
        if (commande == null)
          _AucuneCommande()
        else
          _CommandeEnCours(commande: commande),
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final paiementMobile = commande.paiementMobile;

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
                      'COMMANDE  ·  ${commande.numero}',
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
                      paiementMobile ? 'PAIEMENT À FINALISER' : 'CONFIRMÉE',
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
                paiementMobile ? 'Commande enregistrée' : 'Commande confirmée',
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
                    commande.prix,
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
        const SizedBox(height: 24),
        Text(
          'Avancement',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 15),
        _EtapeSuivi(
          titre: 'Commande enregistrée',
          detail: commande.numero,
          etat: _EtatEtape.terminee,
          derniere: false,
        ),
        _EtapeSuivi(
          titre: paiementMobile
              ? 'Paiement ${commande.modePaiement.libelle} à finaliser'
              : 'Commande transmise au comptoir',
          detail: paiementMobile
              ? 'Le paiement sera confirmé par le service mobile.'
              : 'Paiement sur place au moment du retrait.',
          etat: _EtatEtape.enCours,
          derniere: false,
        ),
        _EtapeSuivi(
          titre: 'Prête au comptoir',
          detail: 'Présente le numéro ${commande.numero} au retrait',
          etat: _EtatEtape.aVenir,
          derniere: true,
        ),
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
                  paiementMobile
                      ? 'Le paiement ${commande.modePaiement.libelle} n’est pas connecté. Aucun paiement n’a été débité.'
                      : 'Tu régleras ${commande.prix} au comptoir au moment du retrait.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurface, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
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

    return SizedBox(
      height: 76,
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
              padding: const EdgeInsets.only(top: 1),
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
    );
  }
}

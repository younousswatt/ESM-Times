import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

class PageHistorique extends StatefulWidget {
  const PageHistorique({super.key});

  @override
  State<PageHistorique> createState() => _PageHistoriqueState();
}

class _PageHistoriqueState extends State<PageHistorique> {
  static const _filtres = ['Tout', 'Récupérées', 'Annulées'];
  int _filtreActif = 0;

  late final Stream<List<Commande>> _historique = CommandeService.instance
      .commandesDe(AuthService.instance.utilisateur.value!.id)
      .map(
        (commandes) =>
            commandes.where((commande) => commande.statut.estTerminee).toList(),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'CAMPUS'),
            Expanded(
              child: StreamBuilder<List<Commande>>(
                stream: _historique,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const Text(
                          'Historique',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Impossible de charger ton historique.',
                          style: TextStyle(color: colors.error),
                        ),
                      ],
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final historique = snapshot.data!;
                  final recuperees = historique
                      .where(
                        (commande) =>
                            commande.statut == StatutCommande.recuperee,
                      )
                      .toList();
                  final annulees = historique
                      .where(
                        (commande) => commande.statut == StatutCommande.annulee,
                      )
                      .toList();
                  final commandesFiltrees = switch (_filtreActif) {
                    1 => recuperees,
                    2 => annulees,
                    _ => historique,
                  };
                  final totalDepense = recuperees.fold<int>(
                    0,
                    (total, commande) => total + commande.montantXof,
                  );

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      Text(
                        'Historique',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Retrouve tes commandes passées et tes retraits.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _ResumeValeur(
                                libelle: 'Commandes récupérées',
                                valeur: '${recuperees.length}',
                                couleurTexte: colors.onPrimary,
                                couleurSecondaire: colors.onPrimary.withValues(
                                  alpha: 0.75,
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 42,
                              color: colors.onPrimary.withValues(alpha: 0.25),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: _ResumeValeur(
                                  libelle: 'Total dépensé',
                                  valeur: Formats.xof(totalDepense),
                                  couleurTexte: colors.onPrimary,
                                  couleurSecondaire: colors.onPrimary
                                      .withValues(alpha: 0.75),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Commandes précédentes',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          Text(
                            '${commandesFiltrees.length}',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(_filtres.length, (index) {
                            final active = _filtreActif == index;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: Key('history-filter-${_filtres[index]}'),
                                label: Text(_filtres[index]),
                                selected: active,
                                onSelected: (_) =>
                                    setState(() => _filtreActif = index),
                                showCheckmark: false,
                                backgroundColor: colors.surface,
                                selectedColor: colors.secondaryContainer,
                                side: BorderSide(
                                  color: active
                                      ? colors.secondaryContainer
                                      : colors.outlineVariant,
                                ),
                                labelStyle: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: colors.primary,
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (commandesFiltrees.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            border: Border.all(color: colors.outlineVariant),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Text(
                            'Aucune commande dans ton historique.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        )
                      else
                        for (final commande in commandesFiltrees)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 11),
                            child: _CarteCommande(commande: commande),
                          ),
                      const SizedBox(height: 5),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.pushReplacementNamed(
                          context,
                          Routeur.routeOffres,
                        ),
                        icon: const Icon(Icons.local_offer_outlined, size: 18),
                        label: const Text('Découvrir les offres du campus'),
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
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const NavBar(currentIndex: 3),
    );
  }
}

class _ResumeValeur extends StatelessWidget {
  const _ResumeValeur({
    required this.libelle,
    required this.valeur,
    required this.couleurTexte,
    required this.couleurSecondaire,
  });

  final String libelle;
  final String valeur;
  final Color couleurTexte;
  final Color couleurSecondaire;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          libelle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: couleurSecondaire),
        ),
        const SizedBox(height: 5),
        Text(
          valeur,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: couleurTexte, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _CarteCommande extends StatelessWidget {
  const _CarteCommande({required this.commande});

  final Commande commande;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final recuperee = commande.statut == StatutCommande.recuperee;
    final couleurStatut = recuperee ? colors.primary : colors.error;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${Formats.moment(commande.creeLe)}  ·  ${commande.reference}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              Icon(
                recuperee ? Icons.check_circle : Icons.cancel,
                color: couleurStatut,
                size: 15,
              ),
              const SizedBox(width: 4),
              Text(
                recuperee ? 'Récupérée' : 'Annulée',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: couleurStatut,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: recuperee
                      ? colors.tertiaryContainer
                      : colors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.restaurant,
                  color: recuperee
                      ? colors.onTertiaryContainer
                      : colors.onErrorContainer,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  commande.articles,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Divider(height: 1, color: colors.outlineVariant),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Total',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const Spacer(),
              Text(
                Formats.xof(commande.montantXof),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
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

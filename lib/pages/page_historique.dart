import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

class PageHistorique extends StatefulWidget {
  const PageHistorique({super.key});

  @override
  State<PageHistorique> createState() => _PageHistoriqueState();
}

class _PageHistoriqueState extends State<PageHistorique> {
  static const _commandes = [
    _CommandeHistorique(
      numero: 'ESM-1028',
      date: 'Hier · 10 h 05',
      articles: 'Sandwich poulet',
      prix: '1 500 F CFA',
      recuperee: true,
    ),
    _CommandeHistorique(
      numero: 'ESM-1023',
      date: 'Mercredi · 9 h 42',
      articles: 'Croissant beurre + jus de bissap',
      prix: '1 400 F CFA',
      recuperee: true,
    ),
    _CommandeHistorique(
      numero: 'ESM-1017',
      date: 'Lundi · 10 h 12',
      articles: 'Pain au chocolat',
      prix: '700 F CFA',
      recuperee: false,
    ),
  ];

  static const _filtres = ['Tout', 'Récupérées', 'Annulées'];
  int _filtreActif = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final commandesFiltrees = _commandes.where((commande) {
      return switch (_filtreActif) {
        1 => commande.recuperee,
        2 => !commande.recuperee,
        _ => true,
      };
    }).toList();

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(badge: 'CAMPUS'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Text(
                    'Historique',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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
                            valeur: '2',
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
                              valeur: '2 900 F CFA',
                              couleurTexte: colors.onPrimary,
                              couleurSecondaire: colors.onPrimary.withValues(
                                alpha: 0.75,
                              ),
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
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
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
                            labelStyle: Theme.of(context).textTheme.labelLarge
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
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Aperçu de l’historique',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ],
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

  final _CommandeHistorique commande;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final couleurStatut = commande.recuperee ? colors.primary : colors.error;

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
                  '${commande.date}  ·  ${commande.numero}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              Icon(
                commande.recuperee ? Icons.check_circle : Icons.cancel,
                color: couleurStatut,
                size: 15,
              ),
              const SizedBox(width: 4),
              Text(
                commande.recuperee ? 'Récupérée' : 'Annulée',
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
                  color: commande.recuperee
                      ? colors.tertiaryContainer
                      : colors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.restaurant,
                  color: commande.recuperee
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
                commande.prix,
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

class _CommandeHistorique {
  const _CommandeHistorique({
    required this.numero,
    required this.date,
    required this.articles,
    required this.prix,
    required this.recuperee,
  });

  final String numero;
  final String date;
  final String articles;
  final String prix;
  final bool recuperee;
}

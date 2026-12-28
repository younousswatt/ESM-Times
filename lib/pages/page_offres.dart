import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/navbar.dart';
import 'package:esmtimes/components/passer_commande.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:material_ui/material_ui.dart';

class PageOffres extends StatefulWidget {
  const PageOffres({super.key});

  @override
  State<PageOffres> createState() => _PageOffresState();
}

class _PageOffresState extends State<PageOffres> {
  static const _offres = [
    _Offre(
      id: 'pause-complete',
      titre: 'Pause complète',
      details: 'Sandwich poulet + jus de bissap',
      prixXof: 1800,
      ancienPrix: '2 300 F CFA',
      categorie: 'Matin',
      economie: '− 500 F',
      icon: Icons.lunch_dining,
    ),
    _Offre(
      id: 'duo-gourmand',
      titre: 'Duo gourmand',
      details: 'Croissant beurre + jus de bissap',
      prixXof: 1100,
      ancienPrix: '1 400 F CFA',
      categorie: 'Matin',
      economie: '− 300 F',
      icon: Icons.bakery_dining,
    ),
    _Offre(
      id: 'pause-salee',
      titre: 'Pause salée',
      details: 'Sandwich viande + pain au chocolat',
      prixXof: 1100,
      ancienPrix: '1 400 F CFA',
      categorie: 'Midi',
      economie: '− 300 F',
      icon: Icons.fastfood,
    ),
  ];

  static const _filtres = ['Tout', 'Matin', 'Midi'];
  int _filtreActif = 0;

  Future<void> _ouvrirDetails(_Offre offre) async {
    final modePaiement = await showModalBottomSheet<ModePaiement>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _DetailsOffre(offre: offre),
    );
    if (modePaiement == null || !mounted) return;

    await passerCommande(
      context,
      offre: offre.titre,
      articles: offre.details,
      montantXof: offre.prixXof,
      modePaiement: modePaiement,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final offresFiltrees = _filtreActif == 0
        ? _offres
        : _offres
              .where((offre) => offre.categorie == _filtres[_filtreActif])
              .toList();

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
                    'Offres du campus',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Les bons plans du matin, à réserver avant la pause.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _CarteVedette(onTap: () => setState(() => _filtreActif = 0)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Formules du campus',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      Text(
                        '${offresFiltrees.length} ${offresFiltrees.length == 1 ? 'offre' : 'offres'}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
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
                  for (final offre in offresFiltrees)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CarteOffre(
                        offre: offre,
                        onTap: () => _ouvrirDetails(offre),
                      ),
                    ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: colors.primary, size: 18),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Retrait au comptoir pendant la pause.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const NavBar(currentIndex: 1),
    );
  }
}

class _CarteVedette extends StatelessWidget {
  const _CarteVedette({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.primary,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 158,
          child: Stack(
            children: [
              Positioned(
                right: -14,
                top: -19,
                child: Container(
                  width: 146,
                  height: 146,
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lunch_dining,
                    color: colors.primary,
                    size: 88,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 136, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'JUSQU’À 500 F ÉCONOMISÉS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Ta pause, sans faire la queue.',
                      maxLines: 2,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Choisis une formule et passe la récupérer.',
                      maxLines: 2,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.82),
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteOffre extends StatelessWidget {
  const _CarteOffre({required this.offre, required this.onTap});

  final _Offre offre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 142),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Container(
            width: 96,
            height: 142,
            color: colors.secondaryContainer,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      offre.economie,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Icon(offre.icon, size: 48, color: colors.onSecondaryContainer),
                Positioned(
                  bottom: 12,
                  child: Icon(
                    Icons.local_drink,
                    size: 22,
                    color: colors.primary.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 12, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offre.titre,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    offre.details,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        offre.prix,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          offre.ancienPrix,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: OutlinedButton.icon(
                      key: Key('open-offer-${offre.id}'),
                      onPressed: onTap,
                      icon: const Icon(Icons.receipt_long_outlined, size: 16),
                      label: const Text('Détails et validation'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        textStyle: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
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

class _DetailsOffre extends StatefulWidget {
  const _DetailsOffre({required this.offre});

  final _Offre offre;

  @override
  State<_DetailsOffre> createState() => _DetailsOffreState();
}

class _DetailsOffreState extends State<_DetailsOffre> {
  ModePaiement? _modePaiement;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final offre = widget.offre;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Détails de la commande',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offre.titre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  offre.details,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSecondaryContainer),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        offre.prix,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Text(
                      offre.economie,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Au lieu de ${offre.ancienPrix}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Mode de paiement',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 9),
          RadioGroup<ModePaiement>(
            groupValue: _modePaiement,
            onChanged: (mode) => setState(() => _modePaiement = mode),
            child: Column(
              children: [
                for (final mode in ModePaiement.values)
                  _OptionPaiement(
                    mode: mode,
                    modeSelectionne: _modePaiement,
                    onTap: () => setState(() => _modePaiement = mode),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _modePaiement == null
                ? 'Choisis comment régler cette commande.'
                : _modePaiement == ModePaiement.surPlace
                ? 'Tu règleras au comptoir au moment du retrait.'
                : 'Le paiement mobile sera à finaliser après validation.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('confirm-order'),
              onPressed: _modePaiement == null
                  ? null
                  : () => Navigator.pop(context, _modePaiement),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('Valider la commande'),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionPaiement extends StatelessWidget {
  const _OptionPaiement({
    required this.mode,
    required this.modeSelectionne,
    required this.onTap,
  });

  final ModePaiement mode;
  final ModePaiement? modeSelectionne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectionne = modeSelectionne == mode;
    final description = switch (mode) {
      ModePaiement.wave || ModePaiement.orangeMoney => 'Paiement mobile',
      ModePaiement.surPlace => 'Au comptoir de la cafétéria',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selectionne ? colors.secondaryContainer : colors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('payment-${mode.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              border: Border.all(
                color: selectionne ? colors.primary : colors.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                if (mode == ModePaiement.wave)
                  Container(
                    key: const Key('wave-logo'),
                    width: 64,
                    height: 36,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Image.asset(
                      'assets/images/logo_wave.png',
                      fit: BoxFit.contain,
                    ),
                  )
                else if (mode == ModePaiement.orangeMoney)
                  Container(
                    key: const Key('orange-money-logo'),
                    width: 64,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7900),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'orange',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  )
                else
                  Icon(Icons.storefront_outlined, color: colors.primary),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.libelle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Radio<ModePaiement>(value: mode, activeColor: colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Offre {
  const _Offre({
    required this.id,
    required this.titre,
    required this.details,
    required this.prixXof,
    required this.ancienPrix,
    required this.categorie,
    required this.economie,
    required this.icon,
  });

  final String id;
  final String titre;
  final String details;
  final int prixXof;
  final String ancienPrix;
  final String categorie;
  final String economie;
  final IconData icon;

  String get prix => Formats.xof(prixXof);
}

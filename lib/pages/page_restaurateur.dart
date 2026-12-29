import 'dart:async';

import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/components/restaurateur/filtre_commandes.dart';
import 'package:esmtimes/components/restaurateur/mise_en_page.dart';
import 'package:esmtimes/components/restaurateur/section_accueil.dart';
import 'package:esmtimes/components/restaurateur/section_cafeteria.dart';
import 'package:esmtimes/components/restaurateur/section_commandes.dart';
import 'package:esmtimes/components/restaurateur/section_menu.dart';
import 'package:esmtimes/components/restaurateur/section_ventes.dart';
import 'package:esmtimes/models/bilan.dart';
import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/models/produit.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:material_ui/material_ui.dart';

enum _Section {
  accueil('Accueil', Icons.dashboard_outlined, Icons.dashboard),
  commandes('Commandes', Icons.receipt_long_outlined, Icons.receipt_long),
  menu('Menu', Icons.restaurant_menu_outlined, Icons.restaurant_menu),
  ventes('Ventes', Icons.bar_chart_outlined, Icons.bar_chart),
  cafeteria('Cafétéria', Icons.storefront_outlined, Icons.storefront);

  const _Section(this.libelle, this.icone, this.iconeActive);

  final String libelle;
  final IconData icone;
  final IconData iconeActive;
}

class PageRestaurateur extends StatefulWidget {
  const PageRestaurateur({super.key});

  @override
  State<PageRestaurateur> createState() => _PageRestaurateurState();
}

class _PageRestaurateurState extends State<PageRestaurateur> {
  _Section _section = _Section.accueil;
  FiltreCommandes _filtre = FiltreCommandes.aPreparer;

  // `null` tant que Firestore n'a pas répondu.
  List<Commande>? _commandes;
  List<Commande>? _ventes;
  List<Produit>? _produits;
  Cafeteria? _cafeteria;
  bool _erreur = false;

  late final List<StreamSubscription<Object>> _abonnements;

  /// Met à jour les temps d'attente affichés.
  late final Timer _horloge;

  @override
  void initState() {
    super.initState();
    final commandes = CommandeService.instance;
    final cafeteria = CafeteriaService.instance;
    _abonnements = [
      _suivre<List<Commande>>(commandes.commandesRecues(), (v) => _commandes = v),
      _suivre<List<Commande>>(
        commandes.commandesDepuis(Periode.mois.debut(DateTime.now())),
        (v) => _ventes = v,
      ),
      _suivre<List<Produit>>(
        cafeteria.produits(),
        (v) => _produits = v,
        secours: const [],
      ),
      _suivre<Cafeteria>(
        cafeteria.cafeteria(),
        (v) => _cafeteria = v,
        secours: const Cafeteria(),
      ),
    ];
    _horloge = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  /// En cas d'erreur, [secours] laisse le reste de l'espace utilisable : le
  /// service continue même si le menu ne se charge pas.
  StreamSubscription<T> _suivre<T>(
    Stream<T> flux,
    ValueChanged<T> garder, {
    T? secours,
  }) => flux.listen(
    (valeur) => setState(() => garder(valeur)),
    onError: (Object _) => setState(() {
      _erreur = true;
      if (secours != null) garder(secours);
    }),
  );

  @override
  void dispose() {
    _horloge.cancel();
    for (final abonnement in _abonnements) {
      abonnement.cancel();
    }
    super.dispose();
  }

  Future<void> _changerOuverture(bool ouverte) async {
    try {
      await CafeteriaService.instance.changerOuverture(ouverte);
    } on ErreurCafeteria catch (e) {
      if (mounted) annoncer(context, e.message);
    }
  }

  void _voirCommandes(FiltreCommandes filtre) => setState(() {
    _filtre = filtre;
    _section = _Section.commandes;
  });

  Widget _contenu() {
    final commandes = _commandes;
    final ventes = _ventes;
    final produits = _produits;
    final cafeteria = _cafeteria;
    if (commandes == null ||
        ventes == null ||
        produits == null ||
        cafeteria == null) {
      return _erreur
          ? const SizedBox.shrink()
          : const Center(child: CircularProgressIndicator());
    }
    return switch (_section) {
      _Section.accueil => SectionAccueil(
        nom: AuthService.instance.utilisateur.value?.nom ?? '',
        cafeteria: cafeteria,
        commandes: commandes,
        bilan: Bilan(ventes, Periode.jour, DateTime.now()),
        onOuverture: _changerOuverture,
        onFiltre: _voirCommandes,
        onVentes: () => setState(() => _section = _Section.ventes),
      ),
      _Section.commandes => SectionCommandes(
        commandes: commandes,
        filtre: _filtre,
        onFiltre: (filtre) => setState(() => _filtre = filtre),
      ),
      _Section.menu => SectionMenu(produits: produits),
      _Section.ventes => SectionVentes(commandes: ventes),
      _Section.cafeteria => SectionCafeteria(
        cafeteria: cafeteria,
        onOuverture: _changerOuverture,
      ),
    };
  }

  /// L'icône de [section], avec le nombre de commandes à préparer.
  Widget _icone(_Section section, {bool active = false}) {
    final aPreparer =
        _commandes?.where(FiltreCommandes.aPreparer.accepte).length ?? 0;
    return Badge(
      isLabelVisible: section == _Section.commandes && aPreparer > 0,
      label: Text('$aPreparer'),
      child: Icon(active ? section.iconeActive : section.icone),
    );
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final large = MediaQuery.sizeOf(context).width >= 840;
    final corps = Column(
      children: [
        if (_erreur)
          MaterialBanner(
            content: const Text(
              'Certaines données ne se chargent pas. Vérifie ta connexion '
              'puis rouvre la page.',
            ),
            leading: Icon(Icons.wifi_off, color: couleurs.error),
            actions: const [SizedBox.shrink()],
          ),
        Expanded(child: _contenu()),
      ],
    );

    return Scaffold(
      backgroundColor: couleurs.surfaceContainerLow,
      body: SafeArea(
        child: Column(
          children: [
            ColoredBox(
              color: couleurs.surface,
              child: const EnTeteMarque(badge: 'RESTO'),
            ),
            Expanded(
              child: !large
                  ? corps
                  : Row(
                      children: [
                        NavigationRail(
                          backgroundColor: couleurs.surface,
                          labelType: NavigationRailLabelType.all,
                          selectedIndex: _section.index,
                          onDestinationSelected: (i) =>
                              setState(() => _section = _Section.values[i]),
                          destinations: [
                            for (final s in _Section.values)
                              NavigationRailDestination(
                                icon: _icone(s),
                                selectedIcon: _icone(s, active: true),
                                label: Text(s.libelle),
                              ),
                          ],
                        ),
                        Expanded(child: corps),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: large
          ? null
          : NavigationBar(
              selectedIndex: _section.index,
              onDestinationSelected: (i) =>
                  setState(() => _section = _Section.values[i]),
              destinations: [
                for (final s in _Section.values)
                  NavigationDestination(
                    key: Key('section-${s.name}'),
                    icon: _icone(s),
                    selectedIcon: _icone(s, active: true),
                    label: s.libelle,
                  ),
              ],
            ),
    );
  }
}

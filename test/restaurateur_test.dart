import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:esmtimes/models/bilan.dart';
import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/models/produit.dart';
import 'package:esmtimes/pages/page_restaurateur.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'aides/session.dart';

class _CafeteriaEnPanne extends CafeteriaService {
  _CafeteriaEnPanne(FakeFirebaseFirestore firestore)
    : super(firestore: firestore);

  @override
  Stream<Cafeteria> cafeteria() => Stream.error('refusé');

  @override
  Stream<List<Produit>> produits() => Stream.error('refusé');
}

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() async => firestore = await connecterEnTest(role: 'restaurateur'));

  Future<DocumentReference<Map<String, dynamic>>> ajouter(
    String reference,
    String statut, {
    Duration age = Duration.zero,
    bool mobile = false,
  }) {
    return firestore.collection('commandes').add({
      'reference': reference,
      'identifiantEtudiant': 'u9',
      'nomEtudiant': 'Moussa Diop',
      'titreOffre': 'Pause salée',
      'articles': 'Sandwich viande + pain au chocolat',
      'montantTotalXof': 1100,
      'moyenPaiement': mobile ? 'WAVE' : 'SUR_PLACE',
      'statutPaiement': mobile ? 'EN_ATTENTE' : 'A_REGLER_SUR_PLACE',
      'statutCommande': statut,
      'creeLe': Timestamp.fromDate(DateTime.now().subtract(age)),
    });
  }

  Future<void> ouvrir(
    WidgetTester tester, {
    String section = 'commandes',
    double largeur = 360,
  }) async {
    tester.view.physicalSize = Size(largeur, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: ThemePerso.modeClair, home: const PageRestaurateur()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('section-$section')));
    await tester.pumpAndSettle();
  }

  Future<void> filtrer(WidgetTester tester, String filtre) async {
    await tester.tap(find.byKey(Key('filtre-$filtre')));
    await tester.pumpAndSettle();
  }

  testWidgets('sans commande, un message l’indique', (tester) async {
    await ouvrir(tester);

    expect(find.text('Aucune commande à préparer.'), findsOneWidget);
  });

  testWidgets('une nouvelle commande apparaît toute seule', (tester) async {
    await ouvrir(tester);
    await ajouter('ESM-AAAAA', 'CONFIRMEE');
    await tester.pumpAndSettle();

    expect(find.text('ESM-AAAAA'), findsOneWidget);
    expect(find.text('Moussa Diop'), findsOneWidget);
    expect(find.text('1 100 F CFA'), findsOneWidget);
    expect(find.text('À encaisser au comptoir'), findsOneWidget);
    expect(find.text('À préparer (1)'), findsOneWidget);
  });

  testWidgets('sans accès au menu, les commandes restent visibles', (
    tester,
  ) async {
    CafeteriaService.instance = _CafeteriaEnPanne(firestore);
    await ajouter('ESM-AAAAA', 'CONFIRMEE');
    await ouvrir(tester);

    expect(find.textContaining('ne se chargent pas'), findsOneWidget);
    expect(find.byKey(const Key('avancer-ESM-AAAAA')), findsOneWidget);
  });

  testWidgets('la plus ancienne à préparer est en haut', (tester) async {
    await ajouter('ESM-RECENT', 'CONFIRMEE');
    await ajouter('ESM-ANCIEN', 'CONFIRMEE', age: const Duration(minutes: 9));
    await ouvrir(tester);

    expect(
      tester.getTopLeft(find.text('ESM-ANCIEN')).dy,
      lessThan(tester.getTopLeft(find.text('ESM-RECENT')).dy),
    );
  });

  testWidgets('les filtres séparent les commandes par statut', (tester) async {
    await ajouter('ESM-CONF', 'CONFIRMEE');
    await ajouter('ESM-PREP', 'EN_PREPARATION');
    await ajouter('ESM-PRET', 'PRETE');
    await ajouter('ESM-WAVE', 'ATTENTE_PAIEMENT', mobile: true);
    await ajouter('ESM-ANNU', 'ANNULEE');
    await ajouter('ESM-HIER', 'RECUPEREE', age: const Duration(days: 1));
    await ouvrir(tester);

    for (final (filtre, reference) in [
      ('aPreparer', 'ESM-CONF'),
      ('enPreparation', 'ESM-PREP'),
      ('pretes', 'ESM-PRET'),
      ('aPayer', 'ESM-WAVE'),
      ('terminees', 'ESM-ANNU'),
    ]) {
      await filtrer(tester, filtre);
      expect(find.textContaining('ESM-'), findsOneWidget, reason: filtre);
      expect(find.text(reference), findsOneWidget, reason: filtre);
    }
  });

  testWidgets('une commande avance jusqu’à sa remise', (tester) async {
    final document = await ajouter('ESM-AAAAA', 'CONFIRMEE');
    await ouvrir(tester);

    for (final (filtre, bouton, statut) in [
      ('aPreparer', 'Commencer', 'EN_PREPARATION'),
      ('enPreparation', 'Marquer prête', 'PRETE'),
      ('pretes', 'Remise à l’étudiant', 'RECUPEREE'),
    ]) {
      await filtrer(tester, filtre);
      await tester.tap(find.text(bouton));
      await tester.pumpAndSettle();
      expect((await document.get())['statutCommande'], statut);
      expect(find.text('ESM-AAAAA'), findsNothing, reason: filtre);
    }

    await filtrer(tester, 'terminees');
    expect(find.text('Récupérée'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('l’annulation demande une confirmation', (tester) async {
    final document = await ajouter('ESM-AAAAA', 'CONFIRMEE');
    await ouvrir(tester);

    await tester.tap(find.byKey(const Key('annuler-ESM-AAAAA')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garder'));
    await tester.pumpAndSettle();
    expect((await document.get())['statutCommande'], 'CONFIRMEE');

    await tester.tap(find.byKey(const Key('annuler-ESM-AAAAA')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmer-annulation')));
    await tester.pumpAndSettle();
    expect((await document.get())['statutCommande'], 'ANNULEE');
  });

  testWidgets('chaque section s’affiche sur petit et grand téléphone', (
    tester,
  ) async {
    await ajouter('ESM-AAAAA', 'RECUPEREE');
    await ajouter('ESM-BBBBB', 'CONFIRMEE');
    for (final largeur in [320.0, 800.0]) {
      for (final section in [
        'accueil',
        'commandes',
        'menu',
        'ventes',
        'cafeteria',
      ]) {
        await tester.pumpWidget(const SizedBox());
        await ouvrir(tester, section: section, largeur: largeur);
        expect(tester.takeException(), isNull, reason: '$section $largeur');
      }
    }
  });

  testWidgets('sur ordinateur, le menu est sur le côté', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: ThemePerso.modeSombre, home: const PageRestaurateur()),
    );
    await tester.pumpAndSettle();

    for (final section in ['Ventes', 'Menu', 'Cafétéria', 'Commandes']) {
      await tester.tap(find.text(section));
      await tester.pumpAndSettle();
    }
    expect(find.text('Commandes reçues'), findsOneWidget);
  });

  testWidgets('l’accueil ferme la cafétéria et mène aux paiements', (
    tester,
  ) async {
    final document = await ajouter(
      'ESM-WAVE',
      'ATTENTE_PAIEMENT',
      mobile: true,
    );
    await document.update({'referencePaiement': 'T-4821'});
    await ouvrir(tester, section: 'accueil');

    await tester.tap(find.byKey(const Key('ouverture')));
    await tester.pumpAndSettle();
    expect(find.text('Cafétéria fermée'), findsOneWidget);
    final reglages = await firestore.doc('parametres/cafeteria').get();
    expect(reglages['ouverte'], isFalse);

    await tester.tap(find.byKey(const Key('paiements-a-verifier')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('payer-ESM-WAVE')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Référence : T-4821'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmer-paiement')));
    await tester.pumpAndSettle();
    expect((await document.get())['statutCommande'], 'CONFIRMEE');
    expect((await document.get())['statutPaiement'], 'PAYE');
  });

  testWidgets('un produit s’ajoute, se modifie, s’épuise et se supprime', (
    tester,
  ) async {
    await firestore.collection('produits').add({
      'nom': 'Fataya',
      'categorie': 'Pains',
      'prix': 200,
      'image': 'beignets.jpeg',
      'disponible': true,
    });
    await ouvrir(tester, section: 'menu');
    Future<Map<String, dynamic>?> lire(String nom) async =>
        (await firestore.collection('produits').get()).docs
            .where((d) => d['nom'] == nom)
            .firstOrNull
            ?.data();
    Future<void> toucher(String cle) async {
      await tester.ensureVisible(find.byKey(Key(cle)));
      await tester.tap(find.byKey(Key(cle)));
      await tester.pumpAndSettle();
    }

    await toucher('ajouter-produit');
    await toucher('enregistrer-produit');
    expect(find.text('Saisis le nom du produit.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('champ-produit')), 'Tiakry');
    await tester.enterText(find.byKey(const Key('champ-prix')), '400');
    await tester.tap(find.text('Douceurs'));
    await toucher('enregistrer-produit');
    expect((await lire('Tiakry'))?['categorie'], 'Douceurs');

    await toucher('disponible-Tiakry');
    expect((await lire('Tiakry'))?['disponible'], isFalse);
    expect(find.text('Épuisé'), findsOneWidget);

    await tester.tap(find.text('Fataya'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('champ-prix')), '250');
    await toucher('enregistrer-produit');
    expect((await lire('Fataya'))?['prix'], 250);

    await tester.tap(find.text('Fataya'));
    await tester.pumpAndSettle();
    await toucher('supprimer-produit');
    await toucher('confirmer-suppression');
    expect(await lire('Fataya'), isNull);
  });

  testWidgets('les réglages gardent l’annonce et les numéros', (tester) async {
    await ouvrir(tester, section: 'cafeteria');

    await tester.enterText(find.byKey(const Key('champ-wave')), 'abc');
    await tester.tap(find.byKey(const Key('enregistrer-reglages')));
    await tester.pumpAndSettle();
    expect(find.text('Ce numéro n’est pas valide.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('champ-wave')), '77 000 00 00');
    await tester.enterText(find.byKey(const Key('champ-annonce')), 'Fermé jeudi');
    await tester.tap(find.byKey(const Key('enregistrer-reglages')));
    await tester.pumpAndSettle();
    final reglages = await firestore.doc('parametres/cafeteria').get();
    expect(reglages['numeroWave'], '77 000 00 00');
    expect(reglages['message'], 'Fermé jeudi');
  });

  testWidgets('les ventes ne comptent que l’argent encaissé', (tester) async {
    await ajouter('ESM-A', 'RECUPEREE');
    await ajouter('ESM-B', 'RECUPEREE', age: const Duration(days: 10));
    await ajouter('ESM-C', 'ANNULEE');
    await ajouter('ESM-D', 'CONFIRMEE');
    final payee = await ajouter('ESM-E', 'CONFIRMEE', mobile: true);
    await payee.update({'statutPaiement': 'PAYE'});
    await ouvrir(tester, section: 'ventes');

    String total() =>
        tester.widget<Text>(find.byKey(const Key('total-encaisse'))).data!;
    expect(total(), '2 200 F CFA');
    await tester.tap(find.byKey(const Key('periode-mois')));
    await tester.pumpAndSettle();
    expect(total(), '3 300 F CFA');
  });

  test('le bilan classe les produits et répartit les jours', () {
    final maintenant = DateTime(2026, 3, 2, 12);
    Commande vente(String articles, int montant, DateTime date) => Commande(
      id: articles,
      reference: 'ESM-A',
      nomEtudiant: 'Awa',
      offre: 'Panier',
      articles: articles,
      montantXof: montant,
      modePaiement: ModePaiement.surPlace,
      statut: StatutCommande.recuperee,
      creeLe: date,
    );
    final bilan = Bilan(
      [
        vente('Fanta × 1, Beignets × 3', 525, maintenant),
        vente('Fanta × 1', 300, DateTime(2026, 2, 24)),
        vente('Fanta × 9', 2700, DateTime(2026, 2, 23, 23, 59)),
      ],
      Periode.semaine,
      maintenant,
    );

    expect(bilan.totalXof, 825);
    expect(bilan.panierMoyenXof, 413);
    expect(bilan.meilleursProduits, [('Beignets', 3), ('Fanta', 2)]);
    expect(bilan.tranches.map((t) => t.montantXof), [300, 0, 0, 0, 0, 0, 525]);
    expect(bilan.tranches.first.repere, '24/02');
  });

  testWidgets('une commande impayée ne peut pas être préparée', (tester) async {
    await ajouter('ESM-WAVE', 'ATTENTE_PAIEMENT', mobile: true);
    await ouvrir(tester);
    await filtrer(tester, 'aPayer');

    expect(find.byKey(const Key('avancer-ESM-WAVE')), findsNothing);
    expect(find.byKey(const Key('annuler-ESM-WAVE')), findsOneWidget);
  });

  test('un changement fondé sur un ancien statut est refusé', () async {
    final document = await ajouter('ESM-AAAAA', 'CONFIRMEE');
    final affichee =
        (await CommandeService.instance.commandesRecues().first).single;
    await document.update({'statutCommande': 'ANNULEE'});

    await expectLater(
      CommandeService.instance.changerStatut(
        affichee,
        StatutCommande.enPreparation,
      ),
      throwsA(isA<ErreurCommande>()),
    );
    expect((await document.get())['statutCommande'], 'ANNULEE');
  });

  test('l’heure précise le jour quand ce n’est pas aujourd’hui', () {
    final maintenant = DateTime.now();
    expect(
      Formats.moment(
        DateTime(maintenant.year, maintenant.month, maintenant.day, 9, 5),
      ),
      '09:05',
    );
    expect(Formats.moment(DateTime(2020, 3, 7, 14, 30)), '07/03 à 14:30');
  });
}

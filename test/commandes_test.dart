import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/models/utilisateur.dart';
import 'package:esmtimes/pages/page_panier.dart';
import 'package:esmtimes/pages/page_suivi.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'aides/session.dart';

const _awa = Utilisateur(
  id: 'u1',
  nom: 'Awa',
  email: 'awa@esmt.sn',
  role: Role.etudiant,
);

class _ServiceEnPanne extends CommandeService {
  _ServiceEnPanne() : super(firestore: FakeFirebaseFirestore());

  @override
  Future<String> valider({
    required Utilisateur etudiant,
    required String offre,
    required String articles,
    required int montantXof,
    required ModePaiement modePaiement,
  }) => throw const ErreurCommande('Connexion internet indisponible.');
}

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() async => firestore = await connecterEnTest());

  Future<String> commander(ModePaiement mode) =>
      CommandeService.instance.valider(
        etudiant: _awa,
        offre: 'Pause',
        articles: 'Pain',
        montantXof: 1800,
        modePaiement: mode,
      );

  Future<void> ajouter(String statut, {String etudiant = 'u1', int jours = 0}) {
    return firestore.collection('commandes').add({
      'reference': 'ESM-$statut'.substring(0, 9),
      'identifiantEtudiant': etudiant,
      'nomEtudiant': 'Awa',
      'titreOffre': 'Offre $statut',
      'articles': 'Pain',
      'montantTotalXof': 500,
      'moyenPaiement': 'SUR_PLACE',
      'statutPaiement': 'A_REGLER_SUR_PLACE',
      'statutCommande': statut,
      'creeLe': Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: jours)),
      ),
    });
  }

  Future<void> ouvrir(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemePerso.modeClair,
        routes: Routeur.routes,
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  test('les montants sont groupés par milliers', () {
    expect(Formats.xof(25), '25 F CFA');
    expect(Formats.xof(1800), '1 800 F CFA');
    expect(Formats.xof(1234567), '1 234 567 F CFA');
  });

  test('une commande sur place est confirmée dès sa création', () async {
    final reference = await commander(ModePaiement.surPlace);

    expect(reference, matches(r'^ESM-[0-9A-Z]{4,8}$'));
    final document =
        (await firestore.collection('commandes').get()).docs.single;
    expect(document['reference'], reference);
    expect(document['identifiantEtudiant'], 'u1');
    expect(document['montantTotalXof'], 1800);
    expect(document['statutCommande'], 'CONFIRMEE');
    expect(document['statutPaiement'], 'A_REGLER_SUR_PLACE');
  });

  test('une commande mobile attend son paiement', () async {
    await commander(ModePaiement.orangeMoney);

    final document =
        (await firestore.collection('commandes').get()).docs.single;
    expect(document['moyenPaiement'], 'ORANGE_MONEY');
    expect(document['statutCommande'], 'ATTENTE_PAIEMENT');
    expect(document['statutPaiement'], 'EN_ATTENTE');
  });

  testWidgets('le suivi montre mes commandes utiles, en temps réel', (
    tester,
  ) async {
    await ajouter('EN_PREPARATION', jours: 1);
    await ajouter('ANNULEE');
    await ajouter('RECUPEREE', jours: 1);
    await ajouter('CONFIRMEE', etudiant: 'u2');
    await ouvrir(tester, const PageSuivi());

    expect(find.text('Offre EN_PREPARATION'), findsOneWidget);
    expect(find.text('Offre ANNULEE'), findsOneWidget);
    expect(find.text('Offre RECUPEREE'), findsNothing);
    expect(find.text('Offre CONFIRMEE'), findsNothing);
    expect(find.textContaining('annulée par le comptoir'), findsOneWidget);

    await ajouter('PRETE');
    await tester.pumpAndSettle();
    expect(find.text('Offre PRETE'), findsOneWidget);
  });

  testWidgets('le panier est gardé si l’envoi échoue', (tester) async {
    CommandeService.instance = _ServiceEnPanne();
    panier.add({'nom': 'Beignets', 'prix': 200});
    addTearDown(panier.clear);
    await ouvrir(tester, const PagePanier());

    await tester.tap(find.text('Sur place'));
    await tester.pumpAndSettle();

    expect(find.text('Connexion internet indisponible.'), findsOneWidget);
    expect(find.text('Beignets × 1'), findsOneWidget);
    expect(panier, hasLength(1));
  });

  testWidgets('le panier est vidé après une commande réussie', (tester) async {
    panier
      ..add({'nom': 'Beignets', 'prix': 200})
      ..add({'nom': 'Biscream', 'prix': 150});
    addTearDown(panier.clear);
    await ouvrir(tester, const PagePanier());

    await tester.tap(find.text('Sur place'));
    await tester.pumpAndSettle();

    expect(find.byType(PageSuivi), findsOneWidget);
    expect(find.text('Beignets × 1, Biscream × 1'), findsOneWidget);
    expect(find.text('350 F CFA'), findsOneWidget);
    expect(panier, isEmpty);
  });
}

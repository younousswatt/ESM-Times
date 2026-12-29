import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/pages/page_restaurateur.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'aides/session.dart';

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

  Future<void> ouvrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: ThemePerso.modeClair, home: const PageRestaurateur()),
    );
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

  testWidgets('une commande impayée ne peut qu’être annulée', (tester) async {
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

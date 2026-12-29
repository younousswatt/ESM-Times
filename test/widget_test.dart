import 'dart:convert';

import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/pages/page_offres.dart';
import 'package:esmtimes/pages/page_historique.dart';
import 'package:esmtimes/pages/page_suivi.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Response, runWithClient;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'aides/session.dart';

void main() {
  setUp(connecterEnTest);

  Widget appWith(Widget page) {
    return MaterialApp(
      theme: ThemePerso.modeClair,
      routes: Routeur.routes,
      home: page,
    );
  }

  // Ouvre les offres avec un faux menu, sans passer par internet.
  Future<void> avecOffres(
    WidgetTester tester,
    Future<void> Function() scenario,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(panier.clear);
    final menu = jsonEncode([
      {
        'nom': 'Beignets',
        'categorie': 'Viennoiseries',
        'prix': 75,
        'image': 'beignets.jpeg',
      },
      {
        'nom': 'Fanta',
        'categorie': 'Boissons',
        'prix': 300,
        'image': 'fanta.jpeg',
      },
    ]);
    await runWithClient(() async {
      await tester.pumpWidget(appWith(const PageOffres()));
      await tester.pumpAndSettle();
      await scenario();
    }, () => MockClient((_) async => Response(menu, 200)));
  }

  testWidgets('les offres se filtrent, s’ajoutent au panier et se commandent', (
    tester,
  ) async {
    await avecOffres(tester, () async {
      expect(find.text('Offres du campus'), findsOneWidget);
      expect(find.text('Beignets'), findsOneWidget);
      expect(find.text('Fanta'), findsOneWidget);

      // La catégorie, puis la recherche.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Boissons'));
      await tester.pumpAndSettle();
      expect(find.text('Beignets'), findsNothing);
      expect(find.text('Fanta'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Tout'));
      await tester.enterText(find.byType(TextField), 'beig');
      await tester.pumpAndSettle();
      expect(find.text('Beignets'), findsOneWidget);
      expect(find.text('Fanta'), findsNothing);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panier · 2 · 150 F CFA'));
      await tester.pumpAndSettle();

      expect(find.text('Beignets × 2'), findsOneWidget);
      expect(find.text('Total : 150 F CFA'), findsOneWidget);
      await tester.tap(find.text('Sur place'));
      await tester.pumpAndSettle();

      expect(find.text('Suivi de commande'), findsOneWidget);
      expect(find.text('Beignets × 2'), findsOneWidget);
      expect(find.text('CONFIRMÉE'), findsOneWidget);
      expect(find.text('150 F CFA'), findsOneWidget);
      expect(find.text('Sur place'), findsOneWidget);
      expect(panier, isEmpty);
    });
  });

  testWidgets('le suivi indique qu’aucune commande n’existe au départ', (
    tester,
  ) async {
    await tester.pumpWidget(appWith(const PageSuivi()));
    await tester.pumpAndSettle();

    expect(find.text('Suivi de commande'), findsOneWidget);
    expect(find.text('Aucune commande en cours'), findsOneWidget);
  });

  testWidgets('un paiement Wave attend la vérification du comptoir', (
    tester,
  ) async {
    final firestore = await connecterEnTest();
    await firestore.doc('parametres/cafeteria').set({'numeroWave': '77 000 00'});
    await avecOffres(tester, () async {
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panier · 1 · 300 F CFA'));
      await tester.pumpAndSettle();
      // Sans numéro, Orange Money n'est pas proposé.
      expect(find.text('Orange Money (pas disponible)'), findsOneWidget);
      await tester.tap(find.text('Wave'));
      await tester.pumpAndSettle();

      expect(find.text('PAIEMENT À FINALISER'), findsOneWidget);
      expect(find.text('1. Envoie 300 F CFA au 77 000 00.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('champ-reference')), 'T-4821');
      await tester.tap(find.byKey(const Key('envoyer-reference')));
      await tester.pumpAndSettle();

      final commande =
          (await firestore.collection('commandes').get()).docs.single;
      expect(commande['referencePaiement'], 'T-4821');
      // L'étudiant ne se déclare pas payé lui-même.
      expect(commande['statutPaiement'], 'EN_ATTENTE');
      expect(find.textContaining('Le comptoir vérifie'), findsOneWidget);
    });
  });

  testWidgets('cafétéria fermée : le panier ne peut pas être commandé', (
    tester,
  ) async {
    final firestore = await connecterEnTest();
    await firestore.doc('parametres/cafeteria').set({'ouverte': false});
    await avecOffres(tester, () async {
      expect(find.textContaining('La cafétéria est fermée'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panier · 1 · 300 F CFA'));
      await tester.pumpAndSettle();
      expect(find.text('Sur place'), findsNothing);
    });
  });

  testWidgets('le menu du restaurateur remplace la carte de base', (
    tester,
  ) async {
    final firestore = await connecterEnTest();
    for (final (nom, disponible) in [('Tiakry', true), ('Fataya', false)]) {
      await firestore.collection('produits').add({
        'nom': nom,
        'categorie': 'Douceurs',
        'prix': 400,
        'image': 'bonbons.jpeg',
        'disponible': disponible,
      });
    }
    await avecOffres(tester, () async {
      expect(find.text('Tiakry'), findsOneWidget);
      expect(find.text('Fataya'), findsNothing);
      expect(find.text('Beignets'), findsNothing);
    });
  });

  testWidgets('un nouveau compte voit un historique vide', (tester) async {
    await tester.pumpWidget(appWith(const PageHistorique()));
    await tester.pumpAndSettle();

    expect(find.text('Commandes précédentes'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    expect(find.text('Aucune commande dans ton historique.'), findsOneWidget);
    expect(find.textContaining('ESM-'), findsNothing);
  });

  testWidgets('le mode clair et sombre sont accessibles depuis l’en-tête', (
    tester,
  ) async {
    expect(ThemePerso.modeClair.scaffoldBackgroundColor, Colors.white);
    expect(ThemePerso.modeSombre.scaffoldBackgroundColor, Colors.black);
    // Le thème clair est celui du premier lancement.
    expect(ThemePerso.modeSelection.value, ThemeMode.light);

    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemePerso.modeSelection,
        builder: (context, themeMode, _) => MaterialApp(
          theme: ThemePerso.modeClair,
          darkTheme: ThemePerso.modeSombre,
          themeMode: themeMode,
          home: const Scaffold(body: EnTeteMarque()),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Passer en mode sombre'));
    await tester.pumpAndSettle();
    expect(ThemePerso.modeSelection.value, ThemeMode.dark);
    expect(find.byTooltip('Passer en mode clair'), findsOneWidget);

    ThemePerso.modeSelection.value = ThemeMode.light;
  });
}

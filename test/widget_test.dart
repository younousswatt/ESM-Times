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

  testWidgets('le suivi garde les paiements mobiles en attente', (
    tester,
  ) async {
    await avecOffres(tester, () async {
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panier · 1 · 300 F CFA'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wave'));
      await tester.pumpAndSettle();

      expect(find.text('Fanta × 1'), findsOneWidget);
      expect(find.text('PAIEMENT À FINALISER'), findsOneWidget);
      expect(
        find.textContaining('Aucun paiement n’a été débité.'),
        findsOneWidget,
      );
      expect(find.text('Wave'), findsOneWidget);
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

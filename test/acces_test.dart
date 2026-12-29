import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/pages/page_accueil.dart';
import 'package:esmtimes/pages/page_connexion.dart';
import 'package:esmtimes/pages/page_profil.dart';
import 'package:esmtimes/pages/page_restaurateur.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'aides/session.dart';

void main() {
  // 360 est la largeur d'un petit téléphone Android.
  Future<void> ouvrir(
    WidgetTester tester,
    String route, {
    double largeur = 360,
  }) async {
    tester.view.physicalSize = Size(largeur, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemePerso.modeClair,
        routes: Routeur.routes,
        initialRoute: route,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sans session, chaque page protégée montre la connexion', (
    tester,
  ) async {
    await connecterEnTest();
    await AuthService.instance.deconnexion();

    for (final route in [
      Routeur.routeAccueil,
      Routeur.routeOffres,
      Routeur.routeSuivi,
      Routeur.routeHistorique,
      Routeur.routeProfil,
      Routeur.routeModifierProfil,
      Routeur.routeSupprimerCompte,
      Routeur.routeRestaurateur,
    ]) {
      await tester.pumpWidget(const SizedBox());
      await ouvrir(tester, route);
      expect(find.byType(PageConnexion), findsOneWidget, reason: route);
      expect(find.byTooltip('Se déconnecter'), findsNothing);
    }
  });

  testWidgets('un étudiant ne voit pas l’espace restaurateur', (tester) async {
    await connecterEnTest();
    // La police de test, très large, fait déborder la bannière d’accueil.
    await ouvrir(tester, Routeur.routeRestaurateur, largeur: 800);

    expect(find.byType(PageRestaurateur), findsNothing);
    expect(find.byType(PageAccueil), findsOneWidget);
  });

  testWidgets('un restaurateur arrive sur son espace', (tester) async {
    await connecterEnTest(role: 'restaurateur');
    await ouvrir(tester, Routeur.routeAccueil);

    expect(find.byType(PageAccueil), findsNothing);
    expect(find.byType(PageRestaurateur), findsOneWidget);
  });

  testWidgets('la déconnexion se confirme, vide le panier et ferme la page', (
    tester,
  ) async {
    await connecterEnTest();
    panier.add({'nom': 'Beignets', 'prix': 200});
    addTearDown(panier.clear);
    await ouvrir(tester, Routeur.routeProfil);

    await tester.scrollUntilVisible(find.text('Se déconnecter'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.byType(PageProfil), findsOneWidget);
    expect(panier, isNotEmpty);

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmer-deconnexion')));
    await tester.pumpAndSettle();
    expect(find.byType(PageConnexion), findsOneWidget);
    expect(panier, isEmpty);
  });
}

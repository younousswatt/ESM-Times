import 'package:esmtimes/pages/page_profil.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'aides/session.dart';

void main() {
  Future<void> ouvrir(WidgetTester tester, String route) async {
    // Petit téléphone Android, assez haut pour voir toute la page.
    tester.view.physicalSize = const Size(360, 1400);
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

  testWidgets('le nom et l’avatar modifiés sont gardés dans Firestore', (
    tester,
  ) async {
    final firestore = await connecterEnTest();
    await ouvrir(tester, Routeur.routeProfil);
    expect(find.text('awa@esmt.sn'), findsOneWidget);

    await tester.tap(find.text('Modifier mon profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('champ-nom')), ' Awa Diallo ');
    await tester.tap(find.byKey(const Key('avatar-lion')));
    await tester.tap(find.byKey(const Key('bouton-enregistrer')));
    await tester.pumpAndSettle();

    expect(find.byType(PageProfil), findsOneWidget);
    expect(find.text('Awa Diallo'), findsOneWidget);
    expect(find.text('🦁'), findsOneWidget);
    final fiche = await firestore.doc('utilisateurs/u1').get();
    expect(fiche['nom'], 'Awa Diallo');
    expect(fiche['avatar'], 'lion');
    expect(fiche['role'], 'etudiant');

    // Revenir à l'initiale efface l'avatar enregistré.
    await AuthService.instance.modifierProfil(nom: 'Awa', avatar: null);
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('un nom vide est refusé', (tester) async {
    final firestore = await connecterEnTest();
    await ouvrir(tester, Routeur.routeModifierProfil);

    await tester.enterText(find.byKey(const Key('champ-nom')), '  ');
    await tester.tap(find.byKey(const Key('bouton-enregistrer')));
    await tester.pumpAndSettle();

    expect(find.text('Saisis ton nom.'), findsOneWidget);
    expect((await firestore.doc('utilisateurs/u1').get())['nom'], 'Awa');
  });
}

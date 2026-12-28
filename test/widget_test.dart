import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:esmtimes/pages/page_offres.dart';
import 'package:esmtimes/pages/page_historique.dart';
import 'package:esmtimes/pages/page_suivi.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('la page des offres détaille et valide une formule', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    CommandeService.commandeEnCours.value = null;
    await tester.pumpWidget(appWith(const PageOffres()));

    expect(find.text('Offres du campus'), findsOneWidget);
    expect(find.text('Pause complète'), findsOneWidget);

    await tester.tap(find.text('Midi'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Pause salée'), findsOneWidget);
    expect(find.text('Pause complète'), findsNothing);

    await tester.tap(find.byKey(const Key('open-offer-pause-salee')));
    await tester.pumpAndSettle();

    expect(find.text('Détails de la commande'), findsOneWidget);
    expect(find.text('Wave'), findsOneWidget);
    expect(find.text('Orange Money'), findsOneWidget);
    expect(find.text('Sur place'), findsOneWidget);
    expect(find.byKey(const Key('wave-logo')), findsOneWidget);
    expect(find.byKey(const Key('orange-money-logo')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('confirm-order')))
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const Key('payment-surPlace')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-order')));
    await tester.pumpAndSettle();

    expect(find.text('Commande confirmée'), findsOneWidget);
    expect(find.text('Sur place'), findsOneWidget);
    expect(find.text('ESM-1032'), findsOneWidget);
  });

  testWidgets('le suivi indique qu’aucune commande n’existe au départ', (
    tester,
  ) async {
    CommandeService.commandeEnCours.value = null;
    await tester.pumpWidget(appWith(const PageSuivi()));

    expect(find.text('Suivi de commande'), findsOneWidget);
    expect(find.text('Aucune commande en cours'), findsOneWidget);
  });

  testWidgets('le suivi garde les paiements mobiles en attente', (
    tester,
  ) async {
    CommandeService.commandeEnCours.value = null;
    await tester.pumpWidget(appWith(const PageOffres()));

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-offer-pause-complete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('payment-wave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-order')));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('PAIEMENT À FINALISER'), findsOneWidget);
    expect(
      find.textContaining('Aucun paiement n’a été débité.'),
      findsOneWidget,
    );
    expect(find.text('Wave'), findsOneWidget);
    CommandeService.commandeEnCours.value = null;
  });

  testWidgets('l’historique filtre les commandes par statut', (tester) async {
    await tester.pumpWidget(appWith(const PageHistorique()));

    expect(find.text('Commandes précédentes'), findsOneWidget);
    await tester.tap(find.byKey(const Key('history-filter-Annulées')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();

    expect(find.textContaining('ESM-1017'), findsOneWidget);
    expect(find.textContaining('ESM-1028'), findsNothing);
    expect(find.textContaining('ESM-1023'), findsNothing);
  });

  testWidgets('le mode clair et sombre sont accessibles depuis l’en-tête', (
    tester,
  ) async {
    expect(ThemePerso.modeClair.scaffoldBackgroundColor, Colors.white);
    expect(ThemePerso.modeSombre.scaffoldBackgroundColor, Colors.black);
    ThemePerso.modeSelection.value = ThemeMode.light;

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

    ThemePerso.modeSelection.value = ThemeMode.system;
  });
}

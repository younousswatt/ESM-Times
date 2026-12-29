import 'package:esmtimes/pages/page_accueil.dart';
import 'package:esmtimes/pages/page_connexion.dart';
import 'package:esmtimes/pages/page_inscription.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

void main() {
  Future<void> ouvrir(
    WidgetTester tester,
    Widget page, {
    String? erreurConnexion,
  }) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('utilisateurs').doc('u1').set({
      'nom': 'Awa',
      'email': 'awa@esmt.sn',
      'role': 'etudiant',
    });
    final auth = MockFirebaseAuth(
      mockUser: MockUser(uid: 'u1', email: 'awa@esmt.sn'),
    );
    if (erreurConnexion != null) {
      whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
          .on(auth)
          .thenThrow(FirebaseAuthException(code: erreurConnexion));
    }
    AuthService.instance = AuthService(auth: auth, firestore: firestore);
    CafeteriaService.instance = CafeteriaService(firestore: firestore);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemePerso.modeClair,
        routes: Routeur.routes,
        home: page,
      ),
    );
  }

  Future<void> remplir(WidgetTester tester, Map<String, String> champs) async {
    for (final MapEntry(:key, :value) in champs.entries) {
      await tester.enterText(find.byKey(Key(key)), value);
    }
  }

  Future<void> toucher(WidgetTester tester, String cle) async {
    await tester.ensureVisible(find.byKey(Key(cle)));
    await tester.tap(find.byKey(Key(cle)));
    await tester.pumpAndSettle();
  }

  testWidgets('la connexion signale les champs invalides', (tester) async {
    await ouvrir(tester, const PageConnexion());

    await remplir(tester, {'champ-email': 'awa'});
    await toucher(tester, 'bouton-connexion');

    expect(find.text('Cette adresse e-mail n’est pas valide.'), findsOneWidget);
    expect(find.text('Saisis ton mot de passe.'), findsOneWidget);
    expect(AuthService.instance.utilisateur.value, isNull);
  });

  testWidgets('la connexion affiche l’erreur et reste utilisable', (
    tester,
  ) async {
    await ouvrir(
      tester,
      const PageConnexion(),
      erreurConnexion: 'invalid-credential',
    );

    await remplir(tester, {
      'champ-email': 'awa@esmt.sn',
      'champ-mot-de-passe': 'faux',
    });
    await toucher(tester, 'bouton-connexion');

    expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('la connexion réussie ouvre l’accueil', (tester) async {
    await ouvrir(tester, const PageConnexion());

    await remplir(tester, {
      'champ-email': 'awa@esmt.sn',
      'champ-mot-de-passe': 'secret1',
    });
    await toucher(tester, 'bouton-connexion');

    expect(find.byType(PageAccueil), findsOneWidget);
    expect(find.byType(PageConnexion), findsNothing);
  });

  testWidgets('le mot de passe peut être affiché', (tester) async {
    await ouvrir(tester, const PageConnexion());
    bool masque() => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(const Key('champ-mot-de-passe')),
            matching: find.byType(EditableText),
          ),
        )
        .obscureText;

    expect(masque(), isTrue);
    await tester.tap(find.byTooltip('Afficher le mot de passe'));
    await tester.pump();
    expect(masque(), isFalse);
  });

  testWidgets('le mot de passe oublié demande un e-mail puis confirme', (
    tester,
  ) async {
    await ouvrir(tester, const PageConnexion());

    await tester.tap(find.text('Mot de passe oublié ?'));
    await tester.pumpAndSettle();
    expect(find.text('Saisis ton adresse e-mail.'), findsOneWidget);

    await remplir(tester, {'champ-email': 'awa@esmt.sn'});
    await tester.tap(find.text('Mot de passe oublié ?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Si un compte existe'), findsOneWidget);
  });

  testWidgets('l’inscription vérifie la confirmation puis connecte', (
    tester,
  ) async {
    await ouvrir(tester, const PageInscription());

    await remplir(tester, {
      'champ-nom': 'Moussa',
      'champ-email': 'moussa@esmt.sn',
      'champ-mot-de-passe': 'secret1',
      'champ-confirmation': 'secret2',
    });
    await toucher(tester, 'bouton-inscription');
    expect(find.text('Les mots de passe sont différents.'), findsOneWidget);

    await remplir(tester, {'champ-confirmation': 'secret1'});
    await toucher(tester, 'bouton-inscription');
    expect(find.byType(PageAccueil), findsOneWidget);
    expect(AuthService.instance.utilisateur.value?.nom, 'Moussa');
  });
}

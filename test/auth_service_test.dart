import 'package:esmtimes/models/utilisateur.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  MockFirebaseAuth authAvecCompte({bool connecte = false}) => MockFirebaseAuth(
    signedIn: connecte,
    mockUser: MockUser(uid: 'u1', email: 'awa@esmt.sn'),
  );

  Future<void> creerProfil(String role) => firestore
      .collection('utilisateurs')
      .doc('u1')
      .set({'nom': 'Awa', 'email': 'awa@esmt.sn', 'role': role});

  Matcher erreur(String message) =>
      throwsA(isA<ErreurAuth>().having((e) => e.message, 'message', message));

  setUp(() => firestore = FakeFirebaseFirestore());

  test('l’inscription crée un profil étudiant et connecte', () async {
    final service = AuthService(auth: MockFirebaseAuth(), firestore: firestore);

    final utilisateur = await service.inscription(
      nom: ' Awa ',
      email: ' awa@esmt.sn ',
      motDePasse: 'secret1',
    );

    final profil = await firestore
        .collection('utilisateurs')
        .doc(utilisateur.id)
        .get();
    expect(profil['nom'], 'Awa');
    expect(profil['email'], 'awa@esmt.sn');
    expect(profil['role'], 'etudiant');
    expect(utilisateur.role, Role.etudiant);
    expect(service.utilisateur.value, same(utilisateur));
  });

  test('la connexion lit le rôle dans Firestore', () async {
    await creerProfil('restaurateur');
    final service = AuthService(auth: authAvecCompte(), firestore: firestore);

    final utilisateur = await service.connexion(
      email: 'awa@esmt.sn',
      motDePasse: 'secret1',
    );

    expect(utilisateur.nom, 'Awa');
    expect(utilisateur.estRestaurateur, isTrue);
  });

  test('un rôle inconnu est traité comme étudiant', () async {
    await creerProfil('admin');
    final service = AuthService(auth: authAvecCompte(), firestore: firestore);

    final utilisateur = await service.connexion(
      email: 'awa@esmt.sn',
      motDePasse: 'secret1',
    );

    expect(utilisateur.role, Role.etudiant);
  });

  test('un mot de passe incorrect donne un message lisible', () async {
    final auth = authAvecCompte();
    whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
        .on(auth)
        .thenThrow(FirebaseAuthException(code: 'invalid-credential'));
    final service = AuthService(auth: auth, firestore: firestore);

    await expectLater(
      service.connexion(email: 'awa@esmt.sn', motDePasse: 'faux'),
      erreur('E-mail ou mot de passe incorrect.'),
    );
    expect(service.utilisateur.value, isNull);
  });

  test('un compte sans profil est refusé et déconnecté', () async {
    final auth = authAvecCompte();
    final service = AuthService(auth: auth, firestore: firestore);

    await expectLater(
      service.connexion(email: 'awa@esmt.sn', motDePasse: 'secret1'),
      erreur('Aucun profil n’est associé à ce compte.'),
    );
    expect(auth.currentUser, isNull);
  });

  test('la réinitialisation ne révèle pas si le compte existe', () async {
    final auth = authAvecCompte();
    whenCalling(Invocation.method(#sendPasswordResetEmail, null))
        .on(auth)
        .thenThrow(FirebaseAuthException(code: 'user-not-found'));
    final service = AuthService(auth: auth, firestore: firestore);

    await expectLater(
      service.reinitialiserMotDePasse('inconnu@esmt.sn'),
      completes,
    );
  });

  test('le profil suit les changements faits dans Firestore', () async {
    await creerProfil('etudiant');
    final service = AuthService(
      auth: authAvecCompte(connecte: true),
      firestore: firestore,
    );
    await service.restaurerSession();

    await firestore.doc('utilisateurs/u1').update({'nom': 'Awa Diallo'});
    await pumpEventQueue();
    expect(service.utilisateur.value?.nom, 'Awa Diallo');
  });

  test('un profil supprimé ailleurs ferme la session', () async {
    await creerProfil('etudiant');
    final auth = authAvecCompte(connecte: true);
    final service = AuthService(auth: auth, firestore: firestore);
    await service.restaurerSession();

    await firestore.doc('utilisateurs/u1').delete();
    await pumpEventQueue();
    expect(service.utilisateur.value, isNull);
    expect(auth.currentUser, isNull);
  });

  test('un mauvais mot de passe ne supprime pas le compte', () async {
    await creerProfil('etudiant');
    final auth = authAvecCompte(connecte: true);
    final service = AuthService(auth: auth, firestore: firestore);
    await service.restaurerSession();
    whenCalling(Invocation.method(#reauthenticateWithCredential, null))
        .on(auth.currentUser!)
        .thenThrow(FirebaseAuthException(code: 'invalid-credential'));

    await expectLater(
      service.supprimerCompte('faux'),
      erreur('Mot de passe incorrect.'),
    );
    expect((await firestore.doc('utilisateurs/u1').get()).exists, isTrue);
    expect(service.utilisateur.value?.nom, 'Awa');
  });

  test('la session est restaurée puis fermée', () async {
    await creerProfil('etudiant');
    final auth = authAvecCompte(connecte: true);
    final service = AuthService(auth: auth, firestore: firestore);

    await service.restaurerSession();
    expect(service.utilisateur.value?.nom, 'Awa');

    await service.deconnexion();
    expect(service.utilisateur.value, isNull);
    expect(auth.currentUser, isNull);
  });
}

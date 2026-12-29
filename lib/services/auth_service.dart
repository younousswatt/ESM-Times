import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:esmtimes/models/utilisateur.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Erreur d'authentification dont le message peut être affiché tel quel.
class ErreurAuth implements Exception {
  const ErreurAuth(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  /// Instance partagée par l'application, remplaçable dans les tests.
  static AuthService instance = AuthService();

  static const _delai = Duration(seconds: 15);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _ecouteProfil;

  /// Utilisateur connecté, ou `null`. Suit la fiche Firestore en temps réel.
  final ValueNotifier<Utilisateur?> utilisateur = ValueNotifier(null);

  DocumentReference<Map<String, dynamic>> _profil(String id) =>
      _firestore.collection('utilisateurs').doc(id);

  /// Retrouve au démarrage la session conservée par Firebase.
  Future<void> restaurerSession() async {
    try {
      final compte = await _auth.authStateChanges().first;
      if (compte == null) return;
      // Hors ligne, ne pas bloquer l'ouverture de l'application : l'écoute
      // continue et rouvre la session dès que le réseau revient.
      await _suivreProfil(compte.uid).timeout(const Duration(seconds: 8));
    } on Exception catch (e) {
      debugPrint('Session non restaurée : $e');
    }
  }

  Future<Utilisateur> connexion({
    required String email,
    required String motDePasse,
  }) {
    return _traduireErreurs(() async {
      final session = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: motDePasse,
      );
      return _suivreProfil(session.user!.uid).timeout(_delai);
    });
  }

  /// Crée toujours un compte étudiant : le rôle restaurateur s'attribue
  /// uniquement depuis la console Firebase.
  Future<Utilisateur> inscription({
    required String nom,
    required String email,
    required String motDePasse,
  }) {
    return _traduireErreurs(() async {
      final session = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: motDePasse,
      );
      final compte = session.user!;
      try {
        await _profil(compte.uid).set({
          'nom': nom.trim(),
          'email': compte.email,
          'role': Role.etudiant.name,
          'creeLe': FieldValue.serverTimestamp(),
        });
      } on FirebaseException {
        // Sans profil, le compte serait inutilisable et l'e-mail bloqué.
        await compte.delete();
        rethrow;
      }
      return _suivreProfil(compte.uid).timeout(_delai);
    });
  }

  Future<void> reinitialiserMotDePasse(String email) {
    return _traduireErreurs(() async {
      try {
        await _auth.sendPasswordResetEmail(email: email.trim());
      } on FirebaseAuthException catch (e) {
        // Ne pas révéler si un compte existe pour cette adresse.
        if (e.code != 'user-not-found') rethrow;
      }
    });
  }

  /// Change le nom et l'avatar ; sans [avatar], l'initiale est affichée.
  Future<void> modifierProfil({required String nom, required String? avatar}) {
    return _traduireErreurs(() async {
      final fiche = _profil(utilisateur.value!.id);
      // Hors ligne, une transaction échoue au lieu d'attendre sans fin.
      await _firestore.runTransaction((transaction) async {
        transaction.update(fiche, {
          'nom': nom.trim(),
          'avatar': avatar ?? FieldValue.delete(),
        });
      }, timeout: _delai);
    });
  }

  Future<void> deconnexion() async {
    _arreterEcoute();
    // Les pages quittent l'écran avant que Firestore ne leur ferme l'accès.
    utilisateur.value = null;
    await _auth.signOut();
  }

  /// Écoute la fiche du compte [id] et renvoie sa première version.
  Future<Utilisateur> _suivreProfil(String id) {
    _arreterEcoute();
    final premier = Completer<Utilisateur>();

    Future<void> fermer(Object erreur) async {
      await deconnexion();
      if (!premier.isCompleted) premier.completeError(erreur);
    }

    _ecouteProfil = _profil(id).snapshots().listen(
      (document) {
        final donnees = document.data();
        if (donnees == null) {
          // Absente du cache ne veut pas dire supprimée : attendre le serveur.
          if (document.metadata.isFromCache) return;
          fermer(const ErreurAuth('Aucun profil n’est associé à ce compte.'));
          return;
        }
        utilisateur.value = Utilisateur.depuisDonnees(id, donnees);
        if (!premier.isCompleted) premier.complete(utilisateur.value);
      },
      onError: (Object erreur) {
        if (!premier.isCompleted) {
          premier.completeError(erreur);
        } else {
          // Le compte n'a plus accès à sa fiche : la session est terminée.
          fermer(erreur);
        }
      },
    );
    return premier.future;
  }

  void _arreterEcoute() {
    _ecouteProfil?.cancel();
    _ecouteProfil = null;
  }

  Future<T> _traduireErreurs<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw ErreurAuth(_message(e.code));
    } on TimeoutException {
      throw ErreurAuth(_message('unavailable'));
    }
  }

  static String _message(String code) => switch (code) {
    'invalid-email' => 'Cette adresse e-mail n’est pas valide.',
    'invalid-credential' ||
    'invalid-login-credentials' ||
    'INVALID_LOGIN_CREDENTIALS' ||
    'user-not-found' ||
    'wrong-password' => 'E-mail ou mot de passe incorrect.',
    'user-disabled' => 'Ce compte a été désactivé.',
    'email-already-in-use' => 'Un compte existe déjà avec cette adresse.',
    'weak-password' => 'Ce mot de passe est trop faible.',
    'too-many-requests' => 'Trop de tentatives. Réessaie dans un moment.',
    'permission-denied' => 'Cette action n’est pas autorisée.',
    'network-request-failed' ||
    'deadline-exceeded' ||
    'unavailable' => 'Connexion internet indisponible.',
    _ => 'Une erreur est survenue. Réessaie.',
  };
}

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

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Utilisateur connecté, ou `null`.
  final ValueNotifier<Utilisateur?> utilisateur = ValueNotifier(null);

  DocumentReference<Map<String, dynamic>> _profil(String id) =>
      _firestore.collection('utilisateurs').doc(id);

  /// Retrouve au démarrage la session conservée par Firebase.
  Future<void> restaurerSession() async {
    try {
      final compte = await _auth.authStateChanges().first;
      if (compte == null) return;
      // Hors ligne, ne pas bloquer l'ouverture de l'application.
      await _chargerProfil(compte.uid).timeout(const Duration(seconds: 8));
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
      return _chargerProfil(session.user!.uid);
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
      return _chargerProfil(compte.uid);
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

  Future<void> deconnexion() async {
    // Les pages quittent l'écran avant que Firestore ne leur ferme l'accès.
    utilisateur.value = null;
    await _auth.signOut();
  }

  Future<Utilisateur> _chargerProfil(String id) async {
    final document = await _profil(id).get();
    final donnees = document.data();
    if (donnees == null) {
      await deconnexion();
      throw const ErreurAuth('Aucun profil n’est associé à ce compte.');
    }
    return utilisateur.value = Utilisateur.depuisDonnees(id, donnees);
  }

  Future<T> _traduireErreurs<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw ErreurAuth(_message(e.code));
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
    'network-request-failed' ||
    'unavailable' => 'Connexion internet indisponible.',
    _ => 'Une erreur est survenue. Réessaie.',
  };
}

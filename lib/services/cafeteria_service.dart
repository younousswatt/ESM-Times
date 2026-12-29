import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/models/produit.dart';
import 'package:esmtimes/services/api_service.dart';
import 'package:flutter/foundation.dart';

/// Erreur dont le message peut être affiché tel quel.
class ErreurCafeteria implements Exception {
  const ErreurCafeteria(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Menu et réglages de la cafétéria. Seul le restaurateur peut les modifier.
class CafeteriaService {
  CafeteriaService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Instance partagée par l'application, remplaçable dans les tests.
  static CafeteriaService instance = CafeteriaService();

  static const _carteDeBase =
      'https://raw.githubusercontent.com/younousswatt/ESM-Times/main/api/produits.json';

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _reglages =>
      _firestore.collection('parametres').doc('cafeteria');

  CollectionReference<Map<String, dynamic>> get _produits =>
      _firestore.collection('produits');

  Stream<Cafeteria> cafeteria() => _reglages.snapshots().map(
    (document) => Cafeteria.depuisDonnees(document.data()),
  );

  Future<void> changerOuverture(bool ouverte) =>
      _executer((t) => t.set(_reglages, {
        'ouverte': ouverte,
      }, SetOptions(merge: true)));

  Future<void> enregistrerReglages({
    required String message,
    required String numeroWave,
    required String numeroOrangeMoney,
  }) => _executer((t) => t.set(_reglages, {
    'message': message.trim(),
    'numeroWave': numeroWave.trim(),
    'numeroOrangeMoney': numeroOrangeMoney.trim(),
  }, SetOptions(merge: true)));

  /// Tous les produits, même indisponibles, par catégorie puis par nom.
  Stream<List<Produit>> produits() => _produits.snapshots().map((resultat) {
    int rang(Produit p) => Produit.categories.indexOf(p.categorie);
    return [
      for (final document in resultat.docs)
        Produit.depuisDonnees(document.id, document.data()),
    ]..sort((a, b) {
      final ecart = rang(a).compareTo(rang(b));
      return ecart != 0 ? ecart : a.nom.compareTo(b.nom);
    });
  });

  /// Ajoute [produit], ou le remplace s'il a déjà un identifiant.
  Future<void> enregistrerProduit(Produit produit) => _executer((t) {
    final document = produit.id.isEmpty
        ? _produits.doc()
        : _produits.doc(produit.id);
    t.set(document, produit.donnees);
  });

  Future<void> changerDisponibilite(Produit produit, bool disponible) =>
      _executer(
        (t) => t.update(_produits.doc(produit.id), {'disponible': disponible}),
      );

  Future<void> supprimerProduit(Produit produit) =>
      _executer((t) => t.delete(_produits.doc(produit.id)));

  /// Copie la carte de `api/produits.json` dans Firestore.
  Future<void> importerCarteDeBase() async {
    final carte = await ApiServices().fetchData(_carteDeBase);
    if (carte is! List) {
      throw const ErreurCafeteria('Connexion internet indisponible.');
    }
    await _executer((t) {
      for (final (i, ligne) in carte.indexed) {
        // Un identifiant fixe évite les doublons si on importe deux fois.
        t.set(
          _produits.doc('base-$i'),
          Produit.depuisDonnees('', Map<String, dynamic>.from(ligne)).donnees,
        );
      }
    });
  }

  /// Menu proposé aux étudiants. Tant que le restaurateur n'a pas créé le
  /// sien, ou si Firestore ne répond pas, c'est la carte de base.
  Future<dynamic> chargerMenu() async {
    try {
      final resultat = await _produits.get().timeout(
        const Duration(seconds: 8),
      );
      if (resultat.docs.isNotEmpty) {
        return [
          for (final document in resultat.docs)
            if (document.data()['disponible'] != false) document.data(),
        ];
      }
    } on Exception catch (e) {
      debugPrint('Menu Firestore indisponible : $e');
    }
    return ApiServices().fetchData(_carteDeBase);
  }

  /// Une transaction échoue hors ligne au lieu d'attendre sans fin.
  Future<void> _executer(void Function(Transaction) action) async {
    try {
      await _firestore.runTransaction(
        (transaction) async => action(transaction),
        timeout: const Duration(seconds: 15),
      );
    } on FirebaseException catch (e) {
      throw ErreurCafeteria(switch (e.code) {
        'unavailable' ||
        'deadline-exceeded' => 'Connexion internet indisponible. Réessaie.',
        'permission-denied' => 'Cette action n’est pas autorisée.',
        _ => 'Une erreur est survenue. Réessaie.',
      });
    }
  }
}

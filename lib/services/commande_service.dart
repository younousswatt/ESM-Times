import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/models/utilisateur.dart';

/// Erreur de commande dont le message peut être affiché tel quel.
class ErreurCommande implements Exception {
  const ErreurCommande(this.message);

  final String message;

  @override
  String toString() => message;
}

class CommandeService {
  CommandeService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Instance partagée par l'application, remplaçable dans les tests.
  static CommandeService instance = CommandeService();

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _commandes =>
      _firestore.collection('commandes');

  /// Enregistre la commande de [etudiant] et renvoie sa référence.
  Future<String> valider({
    required Utilisateur etudiant,
    required String offre,
    required String articles,
    required int montantXof,
    required ModePaiement modePaiement,
  }) async {
    final reference = _nouvelleReference();
    final surPlace = modePaiement == ModePaiement.surPlace;
    final statut = surPlace
        ? StatutCommande.confirmee
        : StatutCommande.attentePaiement;

    await _executer((transaction) async {
      transaction.set(_commandes.doc(), {
        'reference': reference,
        'identifiantEtudiant': etudiant.id,
        'nomEtudiant': etudiant.nom,
        'titreOffre': offre,
        'articles': articles,
        'montantTotalXof': montantXof,
        'moyenPaiement': modePaiement.code,
        'statutPaiement': surPlace ? 'A_REGLER_SUR_PLACE' : 'EN_ATTENTE',
        'statutCommande': statut.code,
        'creeLe': FieldValue.serverTimestamp(),
        'misAJourLe': FieldValue.serverTimestamp(),
      });
    });
    return reference;
  }

  /// Fait passer la commande à [statut], sauf si quelqu'un l'a modifiée depuis
  /// son affichage.
  Future<void> changerStatut(Commande commande, StatutCommande statut) async {
    final document = _commandes.doc(commande.id);
    final change = await _executer((transaction) async {
      final actuel = await transaction.get(document);
      if (actuel.data()?['statutCommande'] != commande.statut.code) {
        return false;
      }
      transaction.update(document, {
        'statutCommande': statut.code,
        'misAJourLe': FieldValue.serverTimestamp(),
      });
      return true;
    });
    if (!change) {
      throw const ErreurCommande('Cette commande vient d’être modifiée.');
    }
  }

  /// L'étudiant indique la [reference] de son transfert Wave ou Orange Money.
  Future<void> declarerPaiement(Commande commande, String reference) =>
      _modifierImpayee(commande, {'referencePaiement': reference.trim()});

  /// Le restaurateur a bien reçu l'argent : la commande peut être préparée.
  Future<void> confirmerPaiement(Commande commande) => _modifierImpayee(
    commande,
    {'statutPaiement': 'PAYE', 'statutCommande': StatutCommande.confirmee.code},
  );

  Future<void> _modifierImpayee(
    Commande commande,
    Map<String, dynamic> changements,
  ) async {
    final document = _commandes.doc(commande.id);
    final change = await _executer((transaction) async {
      final actuel = await transaction.get(document);
      if (actuel.data()?['statutCommande'] !=
          StatutCommande.attentePaiement.code) {
        return false;
      }
      transaction.update(document, {
        ...changements,
        'misAJourLe': FieldValue.serverTimestamp(),
      });
      return true;
    });
    if (!change) {
      throw const ErreurCommande('Cette commande vient d’être modifiée.');
    }
  }

  /// Commandes de l'étudiant en temps réel, la plus récente en premier.
  Stream<List<Commande>> commandesDe(String identifiantEtudiant) => _commandes
      .where('identifiantEtudiant', isEqualTo: identifiantEtudiant)
      .snapshots()
      // Trier ici évite d'avoir à créer un index composé dans Firestore.
      .map(
        (resultat) =>
            _lire(resultat)..sort((a, b) => b.creeLe.compareTo(a.creeLe)),
      );

  /// Les 200 dernières commandes de tous les étudiants, en temps réel.
  /// Les règles Firestore réservent cette lecture au restaurateur.
  Stream<List<Commande>> commandesRecues() => _commandes
      .orderBy('creeLe', descending: true)
      .limit(200)
      .snapshots()
      .map(_lire);

  /// Toutes les commandes passées depuis [debut], pour le bilan des ventes.
  Stream<List<Commande>> commandesDepuis(DateTime debut) => _commandes
      .where('creeLe', isGreaterThanOrEqualTo: Timestamp.fromDate(debut))
      .orderBy('creeLe', descending: true)
      .snapshots()
      .map(_lire);

  List<Commande> _lire(QuerySnapshot<Map<String, dynamic>> resultat) => [
    for (final document in resultat.docs)
      Commande.depuisDonnees(document.id, document.data()),
  ];

  /// Une transaction échoue hors ligne, alors qu'une écriture simple serait
  /// mise en attente et partirait plus tard, à l'insu de l'utilisateur.
  Future<T> _executer<T>(Future<T> Function(Transaction) action) async {
    try {
      return await _firestore.runTransaction(
        action,
        timeout: const Duration(seconds: 15),
      );
    } on FirebaseException catch (e) {
      throw ErreurCommande(switch (e.code) {
        'unavailable' ||
        'deadline-exceeded' => 'Connexion internet indisponible. Réessaie.',
        'permission-denied' => 'Cette action n’est pas autorisée.',
        _ => 'Une erreur est survenue. Réessaie.',
      });
    }
  }

  /// Sans 0, O, 1 ni I, faciles à confondre au comptoir.
  static String _nouvelleReference() {
    const symboles = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    final hasard = Random.secure();
    final code = List.generate(
      5,
      (_) => symboles[hasard.nextInt(symboles.length)],
    ).join();
    return 'ESM-$code';
  }
}

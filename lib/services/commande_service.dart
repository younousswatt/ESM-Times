import 'package:flutter/foundation.dart';

enum ModePaiement { wave, orangeMoney, surPlace }

extension ModePaiementLabel on ModePaiement {
  String get libelle => switch (this) {
    ModePaiement.wave => 'Wave',
    ModePaiement.orangeMoney => 'Orange Money',
    ModePaiement.surPlace => 'Sur place',
  };
}

class Commande {
  const Commande({
    required this.numero,
    required this.offre,
    required this.articles,
    required this.prix,
    required this.modePaiement,
  });

  final String numero;
  final String offre;
  final String articles;
  final String prix;
  final ModePaiement modePaiement;

  bool get paiementMobile => modePaiement != ModePaiement.surPlace;
}

abstract class CommandeService {
  static final ValueNotifier<Commande?> commandeEnCours = ValueNotifier(null);
  static int _prochainNumero = 1032;

  static Commande valider({
    required String offre,
    required String articles,
    required String prix,
    required ModePaiement modePaiement,
  }) {
    final commande = Commande(
      numero: 'ESM-${_prochainNumero++}',
      offre: offre,
      articles: articles,
      prix: prix,
      modePaiement: modePaiement,
    );
    commandeEnCours.value = commande;
    return commande;
  }
}

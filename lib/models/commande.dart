import 'package:cloud_firestore/cloud_firestore.dart';

enum ModePaiement {
  wave('WAVE', 'Wave'),
  orangeMoney('ORANGE_MONEY', 'Orange Money'),
  surPlace('SUR_PLACE', 'Sur place');

  const ModePaiement(this.code, this.libelle);

  /// Valeur enregistrée dans Firestore (voir `backend.md`).
  final String code;
  final String libelle;
}

enum StatutCommande {
  attentePaiement('ATTENTE_PAIEMENT', 'Paiement à finaliser'),
  confirmee('CONFIRMEE', 'Confirmée'),
  enPreparation('EN_PREPARATION', 'En préparation'),
  prete('PRETE', 'Prête'),
  recuperee('RECUPEREE', 'Récupérée'),
  annulee('ANNULEE', 'Annulée');

  const StatutCommande(this.code, this.libelle);

  /// Valeur enregistrée dans Firestore (voir `backend.md`).
  final String code;
  final String libelle;

  bool get estTerminee => this == recuperee || this == annulee;

  /// Étape suivante au comptoir, ou `null` s'il n'y en a pas. Les règles
  /// Firestore n'acceptent que ces changements, plus l'annulation.
  StatutCommande? get suivant => switch (this) {
    confirmee => enPreparation,
    enPreparation => prete,
    prete => recuperee,
    attentePaiement || recuperee || annulee => null,
  };

  bool get estAnnulable =>
      this == attentePaiement || this == confirmee || this == enPreparation;
}

class Commande {
  const Commande({
    required this.id,
    required this.reference,
    required this.nomEtudiant,
    required this.offre,
    required this.articles,
    required this.montantXof,
    required this.modePaiement,
    required this.statut,
    required this.creeLe,
    this.payee = false,
    this.referencePaiement,
  });

  factory Commande.depuisDonnees(String id, Map<String, dynamic> donnees) {
    return Commande(
      id: id,
      reference: donnees['reference'] as String,
      nomEtudiant: donnees['nomEtudiant'] as String,
      offre: donnees['titreOffre'] as String,
      articles: donnees['articles'] as String,
      montantXof: (donnees['montantTotalXof'] as num).toInt(),
      modePaiement: ModePaiement.values.firstWhere(
        (mode) => mode.code == donnees['moyenPaiement'],
      ),
      statut: StatutCommande.values.firstWhere(
        (statut) => statut.code == donnees['statutCommande'],
      ),
      // L'heure du serveur manque tant que l'écriture n'est pas confirmée.
      creeLe:
          (donnees['creeLe'] as Timestamp?)?.toDate().toLocal() ??
          DateTime.now(),
      payee: donnees['statutPaiement'] == 'PAYE',
      referencePaiement: donnees['referencePaiement'] as String?,
    );
  }

  final String id;
  final String reference;
  final String nomEtudiant;
  final String offre;
  final String articles;
  final int montantXof;
  final ModePaiement modePaiement;
  final StatutCommande statut;
  final DateTime creeLe;

  /// Paiement mobile vérifié par le restaurateur.
  final bool payee;

  /// Référence Wave ou Orange Money saisie par l'étudiant.
  final String? referencePaiement;

  /// L'argent est à la cafétéria : payé d'avance, ou réglé au retrait.
  bool get encaissee =>
      statut == StatutCommande.recuperee ||
      (payee && statut != StatutCommande.annulee);

  /// Annulée alors que l'étudiant a payé ou dit avoir payé.
  bool get aRembourser =>
      statut == StatutCommande.annulee && (payee || referencePaiement != null);

  /// `Beignets × 2, Fanta × 1` devient [(Beignets, 2), (Fanta, 1)].
  List<(String, int)> get lignes => [
    for (final article in articles.split(', '))
      if (RegExp(r'^(.+) × (\d+)$').firstMatch(article) case final ligne?)
        (ligne[1]!, int.parse(ligne[2]!))
      else
        (article, 1),
  ];

  bool get paiementMobile => modePaiement != ModePaiement.surPlace;
}

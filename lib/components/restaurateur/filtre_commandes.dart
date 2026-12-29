import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/utils/formats.dart';

enum FiltreCommandes {
  aPreparer('À préparer', 'Aucune commande à préparer.'),
  enPreparation('En préparation', 'Aucune commande en préparation.'),
  pretes('Prêtes', 'Aucune commande n’attend son étudiant.'),
  aPayer('Paiement en attente', 'Aucun paiement mobile en attente.'),
  terminees('Terminées', 'Aucune commande terminée aujourd’hui.');

  const FiltreCommandes(this.libelle, this.messageVide);

  final String libelle;
  final String messageVide;

  bool accepte(Commande commande) => switch (this) {
    aPreparer => commande.statut == StatutCommande.confirmee,
    enPreparation => commande.statut == StatutCommande.enPreparation,
    pretes => commande.statut == StatutCommande.prete,
    aPayer => commande.statut == StatutCommande.attentePaiement,
    terminees =>
      commande.statut.estTerminee &&
          Formats.memeJour(commande.creeLe, DateTime.now()),
  };

  /// Les plus anciennes d'abord, sauf pour les commandes terminées.
  List<Commande> appliquer(List<Commande> recentesDAbord) {
    final retenues = recentesDAbord.where(accepte);
    return this == terminees
        ? retenues.toList()
        : retenues.toList().reversed.toList();
  }
}

import 'package:esmtimes/models/commande.dart';

/// Réglages de la cafétéria, modifiés par le restaurateur.
class Cafeteria {
  const Cafeteria({
    this.ouverte = true,
    this.message = '',
    this.numeroWave = '',
    this.numeroOrangeMoney = '',
  });

  factory Cafeteria.depuisDonnees(Map<String, dynamic>? donnees) => Cafeteria(
    ouverte: donnees?['ouverte'] as bool? ?? true,
    message: donnees?['message'] as String? ?? '',
    numeroWave: donnees?['numeroWave'] as String? ?? '',
    numeroOrangeMoney: donnees?['numeroOrangeMoney'] as String? ?? '',
  );

  final bool ouverte;

  /// Annonce affichée aux étudiants, ou texte vide.
  final String message;
  final String numeroWave;
  final String numeroOrangeMoney;

  /// Numéro sur lequel l'étudiant envoie l'argent.
  String numero(ModePaiement mode) => switch (mode) {
    ModePaiement.wave => numeroWave,
    ModePaiement.orangeMoney => numeroOrangeMoney,
    ModePaiement.surPlace => '',
  };

  /// Un paiement mobile n'est proposé que si son numéro est renseigné.
  bool accepte(ModePaiement mode) =>
      mode == ModePaiement.surPlace || numero(mode).isNotEmpty;
}

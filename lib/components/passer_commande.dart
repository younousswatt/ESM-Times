import 'dart:async';

import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

/// Envoie la commande puis ouvre le suivi. En cas d'échec, affiche l'erreur,
/// reste sur la page et renvoie `false`.
Future<bool> passerCommande(
  BuildContext context, {
  required String offre,
  required String articles,
  required int montantXof,
  required ModePaiement modePaiement,
}) async {
  final etudiant = AuthService.instance.utilisateur.value;
  if (etudiant == null) return false;
  final navigateur = Navigator.of(context, rootNavigator: true);
  final messager = ScaffoldMessenger.of(context);

  // Bloque l'écran pour éviter une double commande.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    ),
  );

  try {
    await CommandeService.instance.valider(
      etudiant: etudiant,
      offre: offre,
      articles: articles,
      montantXof: montantXof,
      modePaiement: modePaiement,
    );
  } on ErreurCommande catch (e) {
    navigateur.pop();
    messager.showSnackBar(SnackBar(content: Text(e.message)));
    return false;
  }
  unawaited(
    navigateur.pushNamedAndRemoveUntil(Routeur.routeSuivi, (_) => false),
  );
  return true;
}

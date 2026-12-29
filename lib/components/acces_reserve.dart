import 'package:esmtimes/models/utilisateur.dart';
import 'package:esmtimes/pages/page_accueil.dart';
import 'package:esmtimes/pages/page_connexion.dart';
import 'package:esmtimes/pages/page_restaurateur.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';

/// Affiche [child] à un utilisateur du bon [role]. Sinon, montre la connexion
/// ou la page de départ de son propre rôle.
class AccesReserve extends StatelessWidget {
  const AccesReserve({super.key, this.role, required this.child});

  /// `null` : toute personne connectée.
  final Role? role;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Utilisateur?>(
      valueListenable: AuthService.instance.utilisateur,
      builder: (context, utilisateur, _) {
        if (utilisateur == null) return const PageConnexion();
        if (role == null || utilisateur.role == role) return child;
        return switch (utilisateur.role) {
          Role.etudiant => const PageAccueil(),
          Role.restaurateur => const PageRestaurateur(),
        };
      },
    );
  }
}

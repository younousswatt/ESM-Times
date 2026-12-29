import 'package:esmtimes/utils/routeur.dart';
import 'package:material_ui/material_ui.dart';

/// Barre de titre du profil et de ses sous-pages.
class BarreProfil extends StatelessWidget implements PreferredSizeWidget {
  const BarreProfil(
    this.titre, {
    super.key,
    this.retour = Routeur.routeProfil,
  });

  final String titre;

  /// Page ouverte par la flèche quand il n'y a rien avant, par exemple après
  /// une actualisation du navigateur.
  final String retour;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: BackButton(
        onPressed: () => Navigator.canPop(context)
            ? Navigator.pop(context)
            : Navigator.pushReplacementNamed(context, retour),
      ),
      title: Text(titre),
    );
  }
}

import 'package:esmtimes/models/avatar.dart';
import 'package:material_ui/material_ui.dart';

/// L'emoji choisi, ou l'initiale du [nom] sans avatar.
class AvatarProfil extends StatelessWidget {
  const AvatarProfil({
    super.key,
    required this.nom,
    required this.avatar,
    required this.rayon,
    this.fond,
    this.couleurTexte,
  });

  final String nom;
  final String? avatar;
  final double rayon;
  final Color? fond;
  final Color? couleurTexte;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final emoji = Avatar.emojis[avatar];
    final initiale = nom.isEmpty ? '?' : nom.characters.first.toUpperCase();

    return CircleAvatar(
      radius: rayon,
      backgroundColor: fond ?? couleurs.secondaryContainer,
      child: Text(
        emoji ?? initiale,
        // La taille suit le cercle, pas le réglage de police du téléphone.
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: rayon * (emoji == null ? 0.8 : 1),
          height: 1.2,
          color: couleurTexte ?? couleurs.onSecondaryContainer,
        ),
      ),
    );
  }
}

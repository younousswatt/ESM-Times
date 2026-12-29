import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:material_ui/material_ui.dart';

/// Prévient l'étudiant : cafétéria fermée, annonce ou consigne de retrait.
class AvisCafeteria extends StatefulWidget {
  const AvisCafeteria({super.key});

  @override
  State<AvisCafeteria> createState() => _AvisCafeteriaState();
}

class _AvisCafeteriaState extends State<AvisCafeteria> {
  late final _cafeteria = CafeteriaService.instance.cafeteria();

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return StreamBuilder<Cafeteria>(
      stream: _cafeteria,
      builder: (context, etat) {
        final cafeteria = etat.data ?? const Cafeteria();
        final ferme = !cafeteria.ouverte;
        final encre = ferme ? couleurs.onErrorContainer : couleurs.onSurface;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ferme
                ? couleurs.errorContainer
                : couleurs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ferme ? Icons.door_front_door_outlined : Icons.schedule,
                color: ferme ? encre : couleurs.primary,
                size: 18,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  [
                    ferme
                        ? 'La cafétéria est fermée pour le moment.'
                        : 'Retrait au comptoir pendant la pause.',
                    if (cafeteria.message.isNotEmpty) cafeteria.message,
                  ].join('\n'),
                  style: TextStyle(color: encre),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

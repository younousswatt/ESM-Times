import 'package:esmtimes/models/bilan.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:material_ui/material_ui.dart';

/// Une barre par heure ou par jour ; toucher une barre donne son montant.
class GraphiqueVentes extends StatelessWidget {
  const GraphiqueVentes({super.key, required this.tranches});

  final List<Tranche> tranches;

  static const _hauteur = 150.0;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final petit = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: couleurs.onSurfaceVariant,
    );
    final maximum = tranches.fold(
      0,
      (m, t) => t.montantXof > m ? t.montantXof : m,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // La hauteur du graphique correspond à la meilleure tranche.
        Text('Maximum : ${Formats.xof(maximum)}', style: petit),
        const SizedBox(height: 6),
        Container(
          height: _hauteur,
          decoration: BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(color: couleurs.outlineVariant),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final tranche in tranches)
                Expanded(child: _barre(context, tranche, maximum)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final tranche in tranches)
              Expanded(
                child: SizedBox(
                  height: 18,
                  // Le repère peut dépasser de sa barre, très fine sur 30 jours.
                  child: OverflowBox(
                    minWidth: 0,
                    maxWidth: 60,
                    child: Text(
                      tranche.repere,
                      textAlign: TextAlign.center,
                      style: petit,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _barre(BuildContext context, Tranche tranche, int maximum) {
    final montant = tranche.montantXof;
    return Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      message: '${tranche.detail} : ${Formats.xof(montant)}',
      // Transparent, pour réagir sur toute la hauteur de la colonne.
      child: ColoredBox(
        color: Colors.transparent,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            constraints: const BoxConstraints(maxWidth: 28),
            height: montant == 0
                ? 0
                : (_hauteur * montant / maximum).clamp(3, _hauteur - 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

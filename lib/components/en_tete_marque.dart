import 'package:esmtimes/components/bouton_deconnexion.dart';
import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:esmtimes/pages/page_profil.dart';
import 'package:esmtimes/services/auth_service.dart';

class EnTeteMarque extends StatelessWidget {
  const EnTeteMarque({super.key, this.badge});

  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/logo2.jpeg',
              width: 42,
              height: 42,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ESM'Times",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'CAFÉTÉRIA  /  ESMT',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.35,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge!,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
          const BoutonProfil(),
          IconButton(
            tooltip: Theme.of(context).brightness == Brightness.dark
                ? 'Passer en mode clair'
                : 'Passer en mode sombre',
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                ThemePerso.basculerMode(Theme.of(context).brightness),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            color: colors.primary,
          ),
          // Seulement pour le restaurateur (l'étudiant passe par le profil)
          if (AuthService.instance.utilisateur.value?.estRestaurateur ?? false)
            const BoutonDeconnexion(),
        ],
      ),
    );
  }
}

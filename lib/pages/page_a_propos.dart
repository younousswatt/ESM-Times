import 'package:esmtimes/components/barre_profil.dart';
import 'package:material_ui/material_ui.dart';

class PageAPropos extends StatelessWidget {
  const PageAPropos({super.key});

  /// À garder identique à `version` dans pubspec.yaml.
  static const version = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const BarreProfil('À propos'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/images/logo2.jpeg',
                width: 96,
                height: 96,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            "ESM'Times",
            textAlign: TextAlign.center,
            style: textes.headlineSmall?.copyWith(
              color: couleurs.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text('Version $version', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Text(
            'Moins de file, plus de pause : commande à la cafétéria de l’ESMT '
            'avant la pause, suis la préparation en direct et récupère ta '
            'commande au comptoir.',
            style: textes.bodyLarge?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 16),
          Text(
            'Projet réalisé par des étudiants d’INGC2, dans le cours de '
            'programmation d’applications mobiles.',
            style: textes.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: "ESM'Times",
              applicationVersion: version,
            ),
            child: const Text('Licences des outils utilisés'),
          ),
        ],
      ),
    );
  }
}

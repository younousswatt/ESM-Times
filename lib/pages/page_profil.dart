import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:esmtimes/utils/theme_perso.dart';

// L'icône qui ouvre le profil
class BoutonProfil extends StatelessWidget {
  const BoutonProfil({super.key});

  @override
  Widget build(BuildContext context) {
    final moi = AuthService.instance.utilisateur.value;
    // Profil réservé à l'étudiant connecté
    if (moi == null || moi.estRestaurateur) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: 'Mon profil',
      visualDensity: VisualDensity.compact,
      color: Theme.of(context).colorScheme.primary,
      icon: const Icon(Icons.account_circle_outlined),
      onPressed: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const PageProfil())),
    );
  }
}

class PageProfil extends StatelessWidget {
  const PageProfil({super.key});

  // Une information du compte, dans une carte
  Widget info(IconData icone, String titre, String valeur) {
    return Card(
      child: ListTile(
        leading: Icon(icone),
        title: Text(titre),
        subtitle: Text(valeur),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moi = AuthService.instance.utilisateur.value;
    final couleurs = Theme.of(context).colorScheme;
    final nom = moi?.nom ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Le bandeau avec l'initiale et le nom
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: couleurs.primary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: couleurs.onPrimary,
                child: Text(nom.isEmpty ? '?' : nom[0].toUpperCase(),
                    style: TextStyle(fontSize: 32, color: couleurs.primary)),
              ),
              const SizedBox(height: 12),
              Text(nom,
                  style: TextStyle(
                      color: couleurs.onPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(height: 16),
          info(Icons.mail_outline, 'E-mail', moi?.email ?? ''),
          info(Icons.school_outlined, 'Statut', 'Étudiant ESMT'),
                    // Interrupteur clair / sombre
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode sombre'),
              value: Theme.of(context).brightness == Brightness.dark,
              onChanged: (_) =>
                  ThemePerso.basculerMode(Theme.of(context).brightness),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
            onPressed: () async {
              panier.clear(); // le prochain utilisateur part de zéro
              Navigator.pop(context); // fermer le profil
              await AuthService.instance.deconnexion();
            },
          ),
        ],
      ),
    );
  }
}
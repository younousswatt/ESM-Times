import 'package:esmtimes/components/avatar_profil.dart';
import 'package:esmtimes/components/barre_profil.dart';
import 'package:esmtimes/components/bouton_deconnexion.dart';
import 'package:esmtimes/models/utilisateur.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/theme_perso.dart';
import 'package:material_ui/material_ui.dart';

// L'icône qui ouvre le profil
class BoutonProfil extends StatelessWidget {
  const BoutonProfil({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Utilisateur?>(
      valueListenable: AuthService.instance.utilisateur,
      builder: (context, moi, _) {
        if (moi == null) return const SizedBox.shrink();
        return IconButton(
          tooltip: 'Mon profil',
          visualDensity: VisualDensity.compact,
          color: Theme.of(context).colorScheme.primary,
          icon: moi.avatar == null
              ? const Icon(Icons.account_circle_outlined)
              : AvatarProfil(nom: moi.nom, avatar: moi.avatar, rayon: 14),
          onPressed: () => Navigator.pushNamed(context, Routeur.routeProfil),
        );
      },
    );
  }
}

class PageProfil extends StatelessWidget {
  const PageProfil({super.key});

  // Une information du compte, dans une carte
  Widget _info(IconData icone, String titre, String valeur) {
    return Card(
      child: ListTile(
        leading: Icon(icone),
        title: Text(titre),
        subtitle: Text(valeur),
      ),
    );
  }

  // Firebase envoie un lien sécurisé pour choisir un nouveau mot de passe
  Future<void> _changerMotDePasse(BuildContext context, String email) async {
    final messages = ScaffoldMessenger.of(context);
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer mon mot de passe'),
        content: Text('Un lien sera envoyé à $email.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Envoyer le lien'),
          ),
        ],
      ),
    );
    if (confirme != true) return;

    String resultat;
    try {
      await AuthService.instance.reinitialiserMotDePasse(email);
      resultat = 'Lien envoyé. Pense à regarder dans les spams.';
    } on ErreurAuth catch (e) {
      resultat = e.message;
    }
    messages.showSnackBar(SnackBar(content: Text(resultat)));
  }

  // Une action ou une page à ouvrir, dans une carte
  Widget _lien(IconData icone, String titre, VoidCallback onTap) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icone),
        title: Text(titre),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BarreProfil('Mon profil', retour: Routeur.routeAccueil),
      // Le profil suit la fiche Firebase en temps réel.
      body: ValueListenableBuilder<Utilisateur?>(
        valueListenable: AuthService.instance.utilisateur,
        builder: (context, moi, _) =>
            moi == null ? const SizedBox.shrink() : _contenu(context, moi),
      ),
    );
  }

  Widget _contenu(BuildContext context, Utilisateur moi) {
    final couleurs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Le bandeau avec l'avatar et le nom
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: couleurs.primary,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              AvatarProfil(
                nom: moi.nom,
                avatar: moi.avatar,
                rayon: 40,
                fond: couleurs.onPrimary,
                couleurTexte: couleurs.primary,
              ),
              const SizedBox(height: 12),
              Text(
                moi.nom,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: couleurs.onPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _info(Icons.mail_outline, 'E-mail', moi.email),
        moi.estRestaurateur
            ? _info(Icons.storefront_outlined, 'Statut', 'Restaurateur ESMT')
            : _info(Icons.school_outlined, 'Statut', 'Étudiant ESMT'),
        _lien(
          Icons.edit_outlined,
          'Modifier mon profil',
          () => Navigator.pushNamed(context, Routeur.routeModifierProfil),
        ),
        _lien(
          Icons.lock_reset,
          'Changer mon mot de passe',
          () => _changerMotDePasse(context, moi.email),
        ),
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
        _lien(
          Icons.description_outlined,
          'Conditions d’utilisation',
          () => Navigator.pushNamed(context, Routeur.routeCgu),
        ),
        _lien(
          Icons.info_outline,
          'À propos',
          () => Navigator.pushNamed(context, Routeur.routeAPropos),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
          onPressed: () => confirmerDeconnexion(context),
        ),
        // Le compte de la cafétéria se retire depuis la console Firebase.
        if (!moi.estRestaurateur) ...[
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: couleurs.error),
            onPressed: () =>
                Navigator.pushNamed(context, Routeur.routeSupprimerCompte),
            child: const Text('Supprimer mon compte'),
          ),
        ],
      ],
    );
  }
}

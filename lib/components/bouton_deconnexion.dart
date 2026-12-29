import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';

/// Demande confirmation, puis vide le panier et ferme la session.
Future<void> confirmerDeconnexion(BuildContext context) async {
  final confirme = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Se déconnecter ?'),
      content: panier.isEmpty ? null : const Text('Ton panier sera vidé.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          key: const Key('confirmer-deconnexion'),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Se déconnecter'),
        ),
      ],
    ),
  );
  if (confirme != true) return;

  // Le prochain utilisateur de l'appareil ne doit rien retrouver.
  panier.clear();
  await AuthService.instance.deconnexion();
}

/// Visible uniquement quand un utilisateur est connecté.
class BoutonDeconnexion extends StatelessWidget {
  const BoutonDeconnexion({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AuthService.instance.utilisateur,
      builder: (context, utilisateur, _) => utilisateur == null
          ? const SizedBox.shrink()
          : IconButton(
              tooltip: 'Se déconnecter',
              visualDensity: VisualDensity.compact,
              onPressed: () => confirmerDeconnexion(context),
              icon: const Icon(Icons.logout),
              color: Theme.of(context).colorScheme.primary,
            ),
    );
  }
}

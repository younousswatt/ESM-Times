import 'package:esmtimes/components/barre_profil.dart';
import 'package:esmtimes/components/cadre_auth.dart';
import 'package:esmtimes/models/panier.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/validateurs.dart';
import 'package:material_ui/material_ui.dart';

class PageSupprimerCompte extends StatefulWidget {
  const PageSupprimerCompte({super.key});

  @override
  State<PageSupprimerCompte> createState() => _PageSupprimerCompteState();
}

class _PageSupprimerCompteState extends State<PageSupprimerCompte> {
  final _formulaire = GlobalKey<FormState>();
  final _motDePasse = TextEditingController();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _supprimer() async {
    if (_enCours || !_formulaire.currentState!.validate()) return;
    // La page disparaît dès que le compte est supprimé.
    final messages = ScaffoldMessenger.of(context);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await AuthService.instance.supprimerCompte(_motDePasse.text);
      panier.clear();
      messages.showSnackBar(
        const SnackBar(content: Text('Ton compte a été supprimé.')),
      );
    } on ErreurAuth catch (e) {
      if (!mounted) return;
      setState(() {
        _enCours = false;
        _erreur = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;
    final erreur = _erreur;

    return Scaffold(
      appBar: const BarreProfil('Supprimer mon compte'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Cette action est définitive.',
            style: textes.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            '• Ton nom, ton e-mail et ton avatar seront effacés de ta fiche.\n'
            '• Tu ne pourras plus te connecter ni suivre tes commandes.\n'
            '• Tes commandes en cours ne sont pas annulées.\n'
            '• Tes commandes passées restent dans le registre de la '
            'cafétéria.',
            style: textes.bodyMedium?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formulaire,
            child: ChampMotDePasse(
              key: const Key('champ-mot-de-passe'),
              controleur: _motDePasse,
              validateur: Validateurs.motDePasse,
              libelle: 'Ton mot de passe, pour confirmer',
            ),
          ),
          const SizedBox(height: 18),
          if (erreur != null) ...[
            MessageErreur(erreur),
            const SizedBox(height: 14),
          ],
          FilledButton(
            key: const Key('bouton-supprimer'),
            onPressed: _enCours ? null : _supprimer,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: couleurs.errorContainer,
              foregroundColor: couleurs.onErrorContainer,
            ),
            child: Text(
              _enCours ? 'Suppression…' : 'Supprimer définitivement',
            ),
          ),
        ],
      ),
    );
  }
}

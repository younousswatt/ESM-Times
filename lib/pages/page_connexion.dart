import 'package:esmtimes/components/cadre_auth.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/validateurs.dart';
import 'package:material_ui/material_ui.dart';

class PageConnexion extends StatefulWidget {
  const PageConnexion({super.key});

  @override
  State<PageConnexion> createState() => _PageConnexionState();
}

class _PageConnexionState extends State<PageConnexion> {
  final _formulaire = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _connecter() async {
    if (_enCours || !_formulaire.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await AuthService.instance.connexion(
        email: _email.text,
        motDePasse: _motDePasse.text,
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routeur.routeAccueil,
        (_) => false,
      );
    } on ErreurAuth catch (e) {
      if (!mounted) return;
      setState(() {
        _enCours = false;
        _erreur = e.message;
      });
    }
  }

  Future<void> _motDePasseOublie() async {
    final erreurEmail = Validateurs.email(_email.text);
    if (erreurEmail != null) {
      setState(() => _erreur = erreurEmail);
      return;
    }
    setState(() => _erreur = null);
    try {
      await AuthService.instance.reinitialiserMotDePasse(_email.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Si un compte existe, un e-mail de réinitialisation a été envoyé.',
          ),
        ),
      );
    } on ErreurAuth catch (e) {
      if (mounted) setState(() => _erreur = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final erreur = _erreur;

    return CadreAuth(
      titre: 'Connexion',
      sousTitre: 'Connecte-toi pour réserver ta pause.',
      children: [
        Form(
          key: _formulaire,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChampAuth(
                  key: const Key('champ-email'),
                  controleur: _email,
                  libelle: 'Adresse e-mail',
                  icone: Icons.mail_outline,
                  clavier: TextInputType.emailAddress,
                  autofill: AutofillHints.email,
                  validateur: Validateurs.email,
                ),
                const SizedBox(height: 14),
                ChampMotDePasse(
                  key: const Key('champ-mot-de-passe'),
                  controleur: _motDePasse,
                  validateur: Validateurs.motDePasse,
                  onValide: _connecter,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _enCours ? null : _motDePasseOublie,
            child: const Text('Mot de passe oublié ?'),
          ),
        ),
        if (erreur != null) ...[
          MessageErreur(erreur),
          const SizedBox(height: 14),
        ],
        BoutonAuth(
          key: const Key('bouton-connexion'),
          libelle: 'Se connecter',
          enCours: _enCours,
          onPressed: _connecter,
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: _enCours
              ? null
              : () => Navigator.pushNamed(context, Routeur.routeInscription),
          child: const Text('Créer un compte étudiant'),
        ),
      ],
    );
  }
}

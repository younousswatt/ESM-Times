import 'package:esmtimes/components/cadre_auth.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/validateurs.dart';
import 'package:material_ui/material_ui.dart';

class PageInscription extends StatefulWidget {
  const PageInscription({super.key});

  @override
  State<PageInscription> createState() => _PageInscriptionState();
}

class _PageInscriptionState extends State<PageInscription> {
  final _formulaire = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  final _confirmation = TextEditingController();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    _motDePasse.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _inscrire() async {
    if (_enCours || !_formulaire.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await AuthService.instance.inscription(
        nom: _nom.text,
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

  @override
  Widget build(BuildContext context) {
    final erreur = _erreur;

    return CadreAuth(
      titre: 'Créer un compte',
      sousTitre: 'Quelques secondes suffisent pour réserver ta première pause.',
      children: [
        Form(
          key: _formulaire,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChampAuth(
                  key: const Key('champ-nom'),
                  controleur: _nom,
                  libelle: 'Nom complet',
                  icone: Icons.person_outline,
                  autofill: AutofillHints.name,
                  validateur: Validateurs.nom,
                ),
                const SizedBox(height: 14),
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
                  autofill: AutofillHints.newPassword,
                  validateur: Validateurs.nouveauMotDePasse,
                ),
                const SizedBox(height: 14),
                ChampMotDePasse(
                  key: const Key('champ-confirmation'),
                  controleur: _confirmation,
                  libelle: 'Confirmer le mot de passe',
                  autofill: AutofillHints.newPassword,
                  validateur: (valeur) => valeur == _motDePasse.text
                      ? null
                      : 'Les mots de passe sont différents.',
                  onValide: _inscrire,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (erreur != null) ...[
          MessageErreur(erreur),
          const SizedBox(height: 14),
        ],
        BoutonAuth(
          key: const Key('bouton-inscription'),
          libelle: 'Créer mon compte',
          enCours: _enCours,
          onPressed: _inscrire,
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, Routeur.routeCgu),
          child: const Text(
            'En créant un compte, tu acceptes les conditions d’utilisation.',
            textAlign: TextAlign.center,
          ),
        ),
        TextButton(
          onPressed: _enCours ? null : () => Navigator.maybePop(context),
          child: const Text('J’ai déjà un compte'),
        ),
      ],
    );
  }
}

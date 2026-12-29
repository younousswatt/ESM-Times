import 'package:esmtimes/components/avatar_profil.dart';
import 'package:esmtimes/components/barre_profil.dart';
import 'package:esmtimes/components/cadre_auth.dart';
import 'package:esmtimes/models/avatar.dart';
import 'package:esmtimes/services/auth_service.dart';
import 'package:esmtimes/utils/routeur.dart';
import 'package:esmtimes/utils/validateurs.dart';
import 'package:material_ui/material_ui.dart';

class PageModifierProfil extends StatefulWidget {
  const PageModifierProfil({super.key});

  @override
  State<PageModifierProfil> createState() => _PageModifierProfilState();
}

class _PageModifierProfilState extends State<PageModifierProfil> {
  final _formulaire = GlobalKey<FormState>();
  late final TextEditingController _nom;
  String? _avatar;
  bool _enCours = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    final moi = AuthService.instance.utilisateur.value;
    _nom = TextEditingController(text: moi?.nom);
    _avatar = moi?.avatar;
  }

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (_enCours || !_formulaire.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await AuthService.instance.modifierProfil(
        nom: _nom.text,
        avatar: _avatar,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profil mis à jour.')));
      Navigator.canPop(context)
          ? Navigator.pop(context)
          : Navigator.pushReplacementNamed(context, Routeur.routeProfil);
    } on ErreurAuth catch (e) {
      if (!mounted) return;
      setState(() {
        _enCours = false;
        _erreur = e.message;
      });
    }
  }

  Widget _choix(String? code) {
    final choisi = code == _avatar;
    return Semantics(
      button: true,
      selected: choisi,
      label: code == null ? 'Mon initiale' : 'Avatar $code',
      excludeSemantics: true,
      child: InkWell(
        key: Key('avatar-${code ?? 'initiale'}'),
        customBorder: const CircleBorder(),
        onTap: _enCours ? null : () => setState(() => _avatar = code),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 3,
              color: choisi
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
            ),
          ),
          child: AvatarProfil(nom: _nom.text.trim(), avatar: code, rayon: 26),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final erreur = _erreur;
    final textes = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const BarreProfil('Modifier mon profil'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: AvatarProfil(
              nom: _nom.text.trim(),
              avatar: _avatar,
              rayon: 48,
            ),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formulaire,
            child: ChampAuth(
              key: const Key('champ-nom'),
              controleur: _nom,
              libelle: 'Nom complet',
              icone: Icons.person_outline,
              validateur: Validateurs.nom,
              actionClavier: TextInputAction.done,
            ),
          ),
          const SizedBox(height: 24),
          Text('Choisis ton avatar', style: textes.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _choix(null),
              for (final code in Avatar.emojis.keys) _choix(code),
            ],
          ),
          const SizedBox(height: 24),
          if (erreur != null) ...[
            MessageErreur(erreur),
            const SizedBox(height: 14),
          ],
          BoutonAuth(
            key: const Key('bouton-enregistrer'),
            libelle: 'Enregistrer',
            enCours: _enCours,
            onPressed: _enregistrer,
          ),
        ],
      ),
    );
  }
}

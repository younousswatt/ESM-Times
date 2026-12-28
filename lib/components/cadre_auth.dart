import 'package:esmtimes/components/en_tete_marque.dart';
import 'package:material_ui/material_ui.dart';

/// Mise en page commune aux écrans de connexion et d'inscription.
class CadreAuth extends StatelessWidget {
  const CadreAuth({
    super.key,
    required this.titre,
    required this.sousTitre,
    required this.children,
  });

  final String titre;
  final String sousTitre;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const EnTeteMarque(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          titre,
                          style: textes.headlineSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          sousTitre,
                          style: textes.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ...children,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChampAuth extends StatelessWidget {
  const ChampAuth({
    super.key,
    required this.controleur,
    required this.libelle,
    required this.icone,
    required this.validateur,
    this.clavier,
    this.autofill,
    this.actionClavier = TextInputAction.next,
  });

  final TextEditingController controleur;
  final String libelle;
  final IconData icone;
  final FormFieldValidator<String> validateur;
  final TextInputType? clavier;
  final String? autofill;
  final TextInputAction actionClavier;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controleur,
      validator: validateur,
      keyboardType: clavier,
      autofillHints: autofill == null ? null : [autofill!],
      textInputAction: actionClavier,
      decoration: _decoration(libelle, icone),
    );
  }
}

class ChampMotDePasse extends StatefulWidget {
  const ChampMotDePasse({
    super.key,
    required this.controleur,
    required this.validateur,
    this.libelle = 'Mot de passe',
    this.autofill = AutofillHints.password,
    this.onValide,
  });

  final TextEditingController controleur;
  final FormFieldValidator<String> validateur;
  final String libelle;
  final String autofill;

  /// Appelé depuis le clavier ; absent, le clavier passe au champ suivant.
  final VoidCallback? onValide;

  @override
  State<ChampMotDePasse> createState() => _ChampMotDePasseState();
}

class _ChampMotDePasseState extends State<ChampMotDePasse> {
  bool _masque = true;

  @override
  Widget build(BuildContext context) {
    final onValide = widget.onValide;

    return TextFormField(
      controller: widget.controleur,
      validator: widget.validateur,
      obscureText: _masque,
      autofillHints: [widget.autofill],
      textInputAction: onValide == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: onValide == null ? null : (_) => onValide(),
      decoration: _decoration(widget.libelle, Icons.lock_outline).copyWith(
        suffixIcon: IconButton(
          tooltip: _masque
              ? 'Afficher le mot de passe'
              : 'Masquer le mot de passe',
          onPressed: () => setState(() => _masque = !_masque),
          icon: Icon(
            _masque ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
    );
  }
}

class MessageErreur extends StatelessWidget {
  const MessageErreur(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(message, style: TextStyle(color: colors.onErrorContainer)),
      ),
    );
  }
}

class BoutonAuth extends StatelessWidget {
  const BoutonAuth({
    super.key,
    required this.libelle,
    required this.enCours,
    required this.onPressed,
  });

  final String libelle;
  final bool enCours;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: enCours ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: enCours
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(libelle),
    );
  }
}

InputDecoration _decoration(String libelle, IconData icone) => InputDecoration(
  labelText: libelle,
  prefixIcon: Icon(icone),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
);

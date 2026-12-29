import 'package:esmtimes/components/cadre_auth.dart';
import 'package:esmtimes/components/restaurateur/mise_en_page.dart';
import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:material_ui/material_ui.dart';

/// Ouverture, annonce aux étudiants et numéros de paiement.
class SectionCafeteria extends StatefulWidget {
  const SectionCafeteria({
    super.key,
    required this.cafeteria,
    required this.onOuverture,
  });

  final Cafeteria cafeteria;
  final ValueChanged<bool> onOuverture;

  @override
  State<SectionCafeteria> createState() => _SectionCafeteriaState();
}

class _SectionCafeteriaState extends State<SectionCafeteria> {
  static final _numero = RegExp(r'^[0-9+ ]{7,20}$');

  final _formulaire = GlobalKey<FormState>();
  late final _message = TextEditingController(text: widget.cafeteria.message);
  late final _wave = TextEditingController(text: widget.cafeteria.numeroWave);
  late final _orange = TextEditingController(
    text: widget.cafeteria.numeroOrangeMoney,
  );
  bool _enCours = false;

  @override
  void dispose() {
    _message.dispose();
    _wave.dispose();
    _orange.dispose();
    super.dispose();
  }

  static String? _validerNumero(String? valeur) {
    final numero = valeur?.trim() ?? '';
    return numero.isEmpty || _numero.hasMatch(numero)
        ? null
        : 'Ce numéro n’est pas valide.';
  }

  Future<void> _enregistrer() async {
    if (_enCours || !_formulaire.currentState!.validate()) return;
    setState(() => _enCours = true);
    var message = 'Réglages enregistrés.';
    try {
      await CafeteriaService.instance.enregistrerReglages(
        message: _message.text,
        numeroWave: _wave.text,
        numeroOrangeMoney: _orange.text,
      );
    } on ErreurCafeteria catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    annoncer(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final ouverte = widget.cafeteria.ouverte;

    return ListeSection(
      children: [
        const TitreSection(
          'Ma cafétéria',
          'Les étudiants voient ces réglages tout de suite.',
        ),
        CarteResto(
          marge: 6,
          child: SwitchListTile(
            title: Text(ouverte ? 'Cafétéria ouverte' : 'Cafétéria fermée'),
            subtitle: Text(
              ouverte
                  ? 'Les commandes sont acceptées.'
                  : 'Les commandes sont bloquées.',
            ),
            value: ouverte,
            onChanged: widget.onOuverture,
          ),
        ),
        const SizedBox(height: 12),
        Form(
          key: _formulaire,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CarteResto(
                titre: 'Annonce aux étudiants',
                child: TextFormField(
                  key: const Key('champ-annonce'),
                  controller: _message,
                  maxLength: 200,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Exemple : plus de sandwichs après 13 h.',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CarteResto(
                titre: 'Paiement par téléphone',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Les étudiants envoient l’argent à ces numéros. '
                      'Laisse vide pour ne pas proposer ce paiement.',
                    ),
                    const SizedBox(height: 14),
                    ChampAuth(
                      key: const Key('champ-wave'),
                      controleur: _wave,
                      libelle: 'Numéro Wave',
                      icone: Icons.phone_android,
                      validateur: _validerNumero,
                      clavier: TextInputType.phone,
                    ),
                    const SizedBox(height: 14),
                    ChampAuth(
                      key: const Key('champ-orange'),
                      controleur: _orange,
                      libelle: 'Numéro Orange Money',
                      icone: Icons.phone_android,
                      validateur: _validerNumero,
                      clavier: TextInputType.phone,
                      actionClavier: TextInputAction.done,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              BoutonAuth(
                key: const Key('enregistrer-reglages'),
                libelle: 'Enregistrer',
                enCours: _enCours,
                onPressed: _enregistrer,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

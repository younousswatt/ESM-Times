import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/services/cafeteria_service.dart';
import 'package:esmtimes/services/commande_service.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Explique à l'étudiant comment régler par Wave ou Orange Money, puis
/// recueille la référence du transfert.
class PaiementMobile extends StatefulWidget {
  const PaiementMobile({super.key, required this.commande});

  final Commande commande;

  @override
  State<PaiementMobile> createState() => _PaiementMobileState();
}

class _PaiementMobileState extends State<PaiementMobile> {
  late final _cafeteria = CafeteriaService.instance.cafeteria();
  final _formulaire = GlobalKey<FormState>();
  late final _reference = TextEditingController(
    text: widget.commande.referencePaiement,
  );
  bool _enCours = false;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  void _dire(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _envoyer() async {
    if (_enCours || !_formulaire.currentState!.validate()) return;
    setState(() => _enCours = true);
    String message = 'Référence envoyée au comptoir.';
    try {
      await CommandeService.instance.declarerPaiement(
        widget.commande,
        _reference.text,
      );
    } on ErreurCommande catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    _dire(message);
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;
    final commande = widget.commande;
    final mode = commande.modePaiement;
    final prix = Formats.xof(commande.montantXof);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: couleurs.primary, width: 1.5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Payer avec ${mode.libelle}',
            style: textes.titleMedium?.copyWith(
              color: couleurs.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          StreamBuilder<Cafeteria>(
            stream: _cafeteria,
            builder: (context, etat) {
              final numero = etat.data?.numero(mode) ?? '';
              if (numero.isEmpty) {
                return const Text('Demande le numéro de paiement au comptoir.');
              }
              return Row(
                children: [
                  Expanded(child: Text('1. Envoie $prix au $numero.')),
                  IconButton(
                    tooltip: 'Copier le numéro',
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: numero));
                      if (mounted) _dire('Numéro copié.');
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          const Text('2. Recopie ici la référence reçue par SMS.'),
          const SizedBox(height: 12),
          Form(
            key: _formulaire,
            child: TextFormField(
              key: const Key('champ-reference'),
              controller: _reference,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: 'Référence du transfert',
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              validator: (valeur) => (valeur ?? '').trim().length < 4
                  ? 'Saisis la référence du transfert.'
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('envoyer-reference'),
            onPressed: _enCours ? null : _envoyer,
            child: Text(
              commande.referencePaiement == null
                  ? 'J’ai payé'
                  : 'Corriger la référence',
            ),
          ),
        ],
      ),
    );
  }
}

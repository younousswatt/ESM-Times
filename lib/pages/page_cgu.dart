import 'package:esmtimes/components/barre_profil.dart';
import 'package:material_ui/material_ui.dart';

/// Conditions générales d'utilisation, lisibles aussi sans être connecté.
class PageCgu extends StatelessWidget {
  const PageCgu({super.key});

  static const _articles = [
    (
      '1. L’application',
      'ESM’Times permet aux étudiants de l’ESMT de commander à la cafétéria '
          'avant la pause, puis de suivre leur commande. C’est un projet '
          'réalisé par des étudiants dans le cadre de leur formation.',
    ),
    (
      '2. Ton compte',
      'Tu crées ton compte avec ton vrai nom et une adresse e-mail qui '
          't’appartient. Garde ton mot de passe pour toi : les commandes '
          'passées avec ton compte sont considérées comme les tiennes.',
    ),
    (
      '3. Tes commandes',
      'Commande seulement ce que tu comptes récupérer. La cafétéria peut '
          'annuler une commande, par exemple si un produit manque.',
    ),
    (
      '4. Le paiement',
      'Le paiement sur place se fait au comptoir. Pour Wave et Orange Money, '
          'tu envoies toi-même l’argent au numéro de la cafétéria, puis tu '
          'saisis la référence. L’application ne débite rien : c’est la '
          'cafétéria qui confirme le paiement.',
    ),
    (
      '5. Tes données',
      'Nous gardons ton nom, ton e-mail, ton avatar et tes commandes. Ils '
          'servent uniquement à faire fonctionner l’application et sont '
          'hébergés par Firebase, un service de Google. La cafétéria voit '
          'ton nom et le contenu de tes commandes.',
    ),
    (
      '6. Supprimer ton compte',
      'Tu peux supprimer ton compte depuis ton profil. Ton nom, ton e-mail et '
          'ton avatar sont alors effacés de ta fiche. Les commandes déjà '
          'passées, avec le nom indiqué dessus, restent dans le registre de '
          'la cafétéria.',
    ),
    (
      '7. Bon usage',
      'N’utilise pas l’application pour gêner le service ou te faire passer '
          'pour quelqu’un d’autre.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const BarreProfil('Conditions d’utilisation'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Version de décembre 2026', style: textes.bodySmall),
          for (final (titre, texte) in _articles) ...[
            const SizedBox(height: 20),
            Text(
              titre,
              style: textes.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(texte, style: textes.bodyMedium?.copyWith(height: 1.45)),
          ],
        ],
      ),
    );
  }
}

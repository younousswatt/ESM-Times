import 'package:esmtimes/components/restaurateur/filtre_commandes.dart';
import 'package:esmtimes/components/restaurateur/mise_en_page.dart';
import 'package:esmtimes/models/bilan.dart';
import 'package:esmtimes/models/cafeteria.dart';
import 'package:esmtimes/models/commande.dart';
import 'package:esmtimes/utils/formats.dart';
import 'package:material_ui/material_ui.dart';

/// Tableau de bord : l'essentiel du service en un coup d'œil.
class SectionAccueil extends StatelessWidget {
  const SectionAccueil({
    super.key,
    required this.nom,
    required this.cafeteria,
    required this.commandes,
    required this.bilan,
    required this.onOuverture,
    required this.onFiltre,
    required this.onVentes,
  });

  final String nom;
  final Cafeteria cafeteria;
  final List<Commande> commandes;
  final Bilan bilan;
  final ValueChanged<bool> onOuverture;
  final ValueChanged<FiltreCommandes> onFiltre;
  final VoidCallback onVentes;

  @override
  Widget build(BuildContext context) {
    final aVerifier = FiltreCommandes.aPayer
        .appliquer(commandes)
        .where((c) => c.referencePaiement != null)
        .length;
    final prochaines = FiltreCommandes.aPreparer
        .appliquer(commandes)
        .take(4)
        .toList();

    return ListeSection(
      children: [
        _banniere(context),
        const SizedBox(height: 16),
        if (aVerifier > 0) ...[
          _paiementsAVerifier(context, aVerifier),
          const SizedBox(height: 16),
        ],
        Grille(
          largeurMin: 150,
          remplir: true,
          children: [
            _tuile(
              context,
              FiltreCommandes.aPreparer,
              Icons.notifications_active_outlined,
            ),
            _tuile(context, FiltreCommandes.enPreparation, Icons.soup_kitchen),
            _tuile(
              context,
              FiltreCommandes.pretes,
              Icons.shopping_bag_outlined,
            ),
            _Chiffre(
              icone: Icons.payments_outlined,
              valeur: Formats.xof(bilan.totalXof),
              libelle: 'Encaissé aujourd’hui',
              onTap: onVentes,
            ),
          ],
        ),
        const SizedBox(height: 16),
        CarteResto(
          titre: 'À préparer maintenant',
          child: prochaines.isEmpty
              ? const Text('Rien en attente. Tout est à jour !')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final commande in prochaines)
                      _prochaine(context, commande),
                    const SizedBox(height: 8),
                    FilledButton(
                      key: const Key('voir-a-preparer'),
                      onPressed: () => onFiltre(FiltreCommandes.aPreparer),
                      child: const Text('Voir les commandes'),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _banniere(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;
    final ouverte = cafeteria.ouverte;

    return CarteResto(
      fond: couleurs.primary,
      marge: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bonjour $nom',
            style: textes.headlineSmall?.copyWith(
              color: couleurs.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ouverte
                ? 'Les étudiants peuvent commander.'
                : 'Les étudiants ne peuvent pas commander.',
            style: textes.bodyMedium?.copyWith(color: couleurs.onPrimary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Switch(
                key: const Key('ouverture'),
                value: ouverte,
                onChanged: onOuverture,
                activeThumbColor: couleurs.onSecondaryContainer,
                activeTrackColor: couleurs.secondaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ouverte ? 'Cafétéria ouverte' : 'Cafétéria fermée',
                  style: textes.titleSmall?.copyWith(
                    color: couleurs.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _paiementsAVerifier(BuildContext context, int nombre) {
    final couleurs = Theme.of(context).colorScheme;

    return CarteResto(
      key: const Key('paiements-a-verifier'),
      fond: couleurs.secondaryContainer,
      onTap: () => onFiltre(FiltreCommandes.aPayer),
      child: Row(
        children: [
          Icon(
            Icons.phone_android,
            color: couleurs.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              nombre == 1
                  ? '1 paiement mobile à vérifier'
                  : '$nombre paiements mobiles à vérifier',
              style: TextStyle(
                color: couleurs.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(Icons.chevron_right, color: couleurs.onSecondaryContainer),
        ],
      ),
    );
  }

  Widget _tuile(BuildContext context, FiltreCommandes filtre, IconData icone) =>
      _Chiffre(
        icone: icone,
        valeur: '${commandes.where(filtre.accepte).length}',
        libelle: filtre.libelle,
        onTap: () => onFiltre(filtre),
      );

  Widget _prochaine(BuildContext context, Commande commande) {
    final couleurs = Theme.of(context).colorScheme;
    final attente = DateTime.now().difference(commande.creeLe);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  commande.nomEtudiant,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  commande.articles,
                  style: TextStyle(color: couleurs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            Formats.duree(attente),
            style: TextStyle(
              color: couleurs.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chiffre extends StatelessWidget {
  const _Chiffre({
    required this.icone,
    required this.valeur,
    required this.libelle,
    required this.onTap,
  });

  final IconData icone;
  final String valeur;
  final String libelle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final textes = Theme.of(context).textTheme;

    return CarteResto(
      onTap: onTap,
      marge: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: couleurs.primary),
          const SizedBox(height: 12),
          // Un gros montant rétrécit au lieu de passer à la ligne.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valeur,
              style: textes.headlineSmall?.copyWith(
                color: couleurs.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            libelle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textes.bodySmall?.copyWith(
              color: couleurs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

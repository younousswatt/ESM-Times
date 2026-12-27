# ESM'Times

Application mobile de cafétéria pour permettre aux étudiants de consulter les
offres du campus, réserver avant la pause et suivre le retrait de leur commande.

## j'ai fait les pages suivantes

### Offres

- Affiche les formules du campus et permet de les filtrer par moment (`Tout`,
  `Matin`, `Midi`).
- Le bouton **Détails et validation** ouvre le récapitulatif de la formule :
  articles, prix remisé et économie.
- La validation demande un moyen de paiement : Wave, Orange Money ou paiement
  sur place. Une commande validée est transmise à l’écran Suivi.

### Suivi

- Affiche un état vide lorsqu’aucune commande n’a été créée.
- Après validation d’une offre, affiche le numéro, les articles, le montant, le
  moyen de paiement et les étapes de retrait.
- Les commandes Wave et Orange Money restent « à finaliser » : aucun paiement
  n’est lancé ni débité tant que l’intégration des prestataires n’est pas faite.
- Le paiement sur place est indiqué comme payable au comptoir.

### Historique

- Affiche les commandes précédentes, leur montant et leur statut.
- Permet de filtrer les commandes récupérées et annulées.
- Le résumé et les commandes affichées sont actuellement des données d’aperçu.

## État actuel des intégrations

Les offres de l’écran Offres, les lignes de l’Historique et la commande créée
après validation sont des données locales de démonstration. `CommandeService`
conserve la commande en mémoire pendant l’exécution de l’application ; elle
n’est ni persistée ni partagée entre appareils. `ApiServices.fetchData(url)` est
un utilitaire générique et n’est pas encore relié à ces écrans.

Les prix et articles du catalogue d’exemple se trouvent dans
[`api/produits.json`](./api/produits.json). La conception du contrat API, des
structures de données, des statuts et des variables d’environnement est décrite
dans [`backend.md`](./backend.md). Ce document est une spécification à préparer,
pas un backend existant.

## Lancer l’application

```sh
flutter pub get
flutter run
```

Lancer les tests widget :

```sh
flutter test
```
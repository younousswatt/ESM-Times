# ESM'Times

Application mobile de cafétéria pour permettre aux étudiants de consulter les
offres du campus, réserver avant la pause et suivre le retrait de leur commande.

## j'ai fait les pages suivantes

### Connexion et inscription

- Un étudiant crée son compte avec son nom, son e-mail et un mot de passe
  (Firebase Auth). La session est gardée au redémarrage.
- Après connexion, chacun arrive sur sa page selon son rôle : le menu pour un
  étudiant, les commandes reçues pour le restaurateur.
- Le mot de passe oublié se réinitialise par e-mail.

### Profil

- S’ouvre depuis l’icône en haut de l’écran et suit la fiche Firestore en temps
  réel. La session reste ouverte au redémarrage.
- Modifie le nom et l’avatar, choisi parmi des emojis définis dans
  `lib/models/avatar.dart`. L’adresse e-mail n’est pas modifiable.
- Donne accès au changement de mot de passe par e-mail, au mode sombre, aux
  conditions d’utilisation, à la page À propos et à la déconnexion.
- Un étudiant peut supprimer son compte après vérification du mot de passe. Les
  commandes restent dans le registre de la cafétéria.

### Espace restaurateur

Cinq sections, avec un menu en bas sur téléphone et sur le côté sur ordinateur :

- **Accueil** : ouverture de la cafétéria, commandes à chaque étape, argent
  encaissé du jour et paiements à vérifier.
- **Commandes** : toutes les commandes en temps réel, les plus anciennes en
  premier, avec recherche et filtres. Chacune avance (en préparation, prête,
  remise) ou s’annule après confirmation.
- **Menu** : ajout, modification et suppression des produits, prix, photo et
  rupture de stock. Un bouton importe d’abord la carte de `api/produits.json`.
- **Ventes** : argent encaissé aujourd’hui, sur 7 ou 30 jours, produits les plus
  vendus, moyens de paiement et remboursements à vérifier.
- **Cafétéria** : annonce aux étudiants, numéros Wave et Orange Money.

### Offres et panier

- Affiche le menu du restaurateur, ou la carte de `api/produits.json` tant
  qu’il n’a pas créé le sien. Les produits épuisés sont masqués.
- Filtre par catégorie, recherche un produit et l’ajoute au panier.
- Le panier règle les quantités et propose Wave, Orange Money ou le paiement
  sur place. Il est bloqué quand la cafétéria est fermée.

### Suivi

- Affiche un état vide lorsqu’il n’y a pas de commande à suivre.
- Affiche les commandes en cours et celles terminées dans la journée : numéro,
  articles, montant, moyen de paiement et étapes de retrait.
- L’avancement change en temps réel quand le restaurateur traite la commande.
- Pour Wave et Orange Money, l’étudiant envoie l’argent au numéro affiché puis
  saisit la référence du transfert. Le restaurateur vérifie et confirme.
  L’application ne débite rien elle-même.
- Le paiement sur place est indiqué comme payable au comptoir.

### Historique

- Affiche les commandes précédentes, leur montant et leur statut.
- Permet de filtrer les commandes récupérées et annulées.
- Affiche le nombre de commandes récupérées et le total dépensé.

## État actuel des intégrations

Les comptes, les commandes, le menu et les réglages de la cafétéria sont dans
Firebase (Auth et Firestore, projet `esm-times`) : ils sont conservés et partagés
entre appareils. Le paiement mobile est vérifié à la main par le restaurateur :
le débit automatique demande un compte marchand Wave ou Orange Money et un
serveur.

Les prix et articles du catalogue d’exemple se trouvent dans
[`api/produits.json`](./api/produits.json). La conception du contrat API, des
structures de données, des statuts et des variables d’environnement est décrite
dans [`backend.md`](./backend.md), qui précise aussi ce qui est déjà en place.

## Firebase

- Seuls **Android et le web** sont configurés. Pour une autre plateforme, lancer
  `flutterfire configure --project=esm-times`.
- Les droits d’accès sont dans [`firestore.rules`](./firestore.rules). Après une
  modification, les publier avec
  `firebase deploy --only firestore:rules --project esm-times`.

### Créer un compte restaurateur

L’inscription ne crée que des comptes étudiants. Pour un compte restaurateur :

1. s’inscrire normalement dans l’application ;
2. dans la console Firebase, ouvrir Firestore, collection `utilisateurs` ;
3. dans la fiche du compte, remplacer `role` par `restaurateur` ;
4. se déconnecter puis se reconnecter dans l’application.

## Lancer l’application

```sh
flutter pub get
flutter run
```

Lancer les tests widget :

```sh
flutter test
```

Les tests utilisent un faux Firebase : ils ne touchent pas au vrai projet. Ils
échouent si le chemin du dossier contient une apostrophe.

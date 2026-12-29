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

### Profil (étudiant)

- S’ouvre depuis l’icône en haut de l’écran et suit la fiche Firestore en temps
  réel. La session reste ouverte au redémarrage.
- Modifie le nom et l’avatar, choisi parmi des emojis définis dans
  `lib/models/avatar.dart`. L’adresse e-mail n’est pas modifiable.
- Donne accès au changement de mot de passe par e-mail, aux conditions
  d’utilisation, à la page À propos et à la déconnexion.
- Supprime le compte après vérification du mot de passe. Les commandes restent
  dans le registre de la cafétéria.

### Espace restaurateur

- Affiche les commandes de tous les étudiants en temps réel, les plus anciennes
  à préparer en premier.
- Filtres : à préparer, en préparation, prêtes, paiement en attente, terminées
  du jour.
- Fait avancer une commande (en préparation, prête, remise à l’étudiant) ou
  l’annule après confirmation.

### Offres

- Affiche les formules du campus et permet de les filtrer par moment (`Tout`,
  `Matin`, `Midi`).
- Le bouton **Détails et validation** ouvre le récapitulatif de la formule :
  articles, prix remisé et économie.
- La validation demande un moyen de paiement : Wave, Orange Money ou paiement
  sur place. Une commande validée est transmise à l’écran Suivi.

### Suivi

- Affiche un état vide lorsqu’il n’y a pas de commande à suivre.
- Affiche les commandes en cours et celles terminées dans la journée : numéro,
  articles, montant, moyen de paiement et étapes de retrait.
- L’avancement change en temps réel quand le restaurateur traite la commande.
- Les commandes Wave et Orange Money restent « à finaliser » : aucun paiement
  n’est lancé ni débité tant que l’intégration des prestataires n’est pas faite.
- Le paiement sur place est indiqué comme payable au comptoir.

### Historique

- Affiche les commandes précédentes, leur montant et leur statut.
- Permet de filtrer les commandes récupérées et annulées.
- Le résumé et les commandes affichées sont actuellement des données d’aperçu.

## État actuel des intégrations

Les comptes et les commandes sont dans Firebase (Auth et Firestore, projet
`esm-times`) : ils sont conservés et partagés entre appareils. Les offres et les
lignes de l’Historique restent des données locales de démonstration.
`ApiServices.fetchData(url)` est un utilitaire générique et n’est pas encore
relié aux pages Offres, Suivi et Historique.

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

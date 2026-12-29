# ESM'Times

ESM'Times est une application Flutter de cafétéria pensée pour simplifier les
pauses sur le campus. Les étudiants consultent la carte, commandent à l’avance
et suivent la préparation de leur commande. Le restaurateur gère la cafétéria
depuis un espace dédié.

## Ce que l’application permet

### Côté étudiant

- Créer un compte, se connecter et retrouver sa session.
- Parcourir les offres et les produits, puis composer un panier.
- Commander avec Wave, Orange Money ou un paiement au comptoir.
- Suivre l’avancement de la commande et consulter son historique.
- Gérer son profil, son avatar et le thème clair ou sombre.

### Côté restaurateur

- Consulter un tableau de bord de l’activité.
- Traiter les commandes et mettre à jour leur état jusqu’au retrait.
- Gérer les produits, leurs prix, leurs photos et leur disponibilité.
- Consulter les ventes et configurer les informations de la cafétéria.

L’accès aux écrans dépend du rôle du compte : étudiant ou restaurateur.

## Fonctionnement actuel

L’application est écrite en Flutter et utilise Firebase Authentication pour les
comptes, et Cloud Firestore pour les profils, les commandes, le menu et les
réglages de la cafétéria. Les mises à jour des commandes sont visibles en temps
réel. Les règles d’accès Firestore sont définies dans
[`firestore.rules`](./firestore.rules).

Les paiements Wave et Orange Money ne sont pas débités automatiquement :
l’étudiant effectue le transfert puis fournit sa référence, et le restaurateur
le vérifie manuellement. Le paiement au comptoir reste également possible.

Un catalogue d’exemple est fourni dans [`api/produits.json`](./api/produits.json)
et peut servir de carte initiale. La conception d’une API dédiée et les pistes
d’évolution du backend sont décrites dans [`backend.md`](./backend.md) ; cette
API n’est pas le backend utilisé actuellement par l’application.

## Organisation du dépôt

- `lib/pages/` : écrans étudiants et restaurateur.
- `lib/components/` : composants d’interface réutilisables.
- `lib/services/` : accès à l’authentification, aux commandes et aux données de
  la cafétéria.
- `lib/models/` : modèles des données de l’application.
- `lib/utils/` : navigation, thème et utilitaires.
- `assets/images/` : logo et images du catalogue.
- `api/produits.json` : catalogue local d’exemple.
- `firestore.rules` : règles de sécurité Firestore.
- `backend.md` : état actuel et spécification d’évolution du backend.

## Démarrer le projet

Prérequis : Flutter installé et accès au projet Firebase configuré.

```sh
flutter pub get
flutter run
```

Les options Firebase sont dans [`lib/firebase_options.dart`](./lib/firebase_options.dart).
La configuration actuelle du projet cible Android et le Web. Pour ajouter une
autre plateforme, configurez-la avec FlutterFire :

```sh
flutterfire configure --project=esm-times
```

Pour exécuter les tests :

```sh
flutter test
```

## Rôle restaurateur

L’inscription crée un compte étudiant. Pour donner le rôle restaurateur à un
compte de test :

1. Créez le compte depuis l’application.
2. Dans la console Firebase, ouvrez Firestore et la collection `utilisateurs`.
3. Modifiez le champ `role` de sa fiche en `restaurateur`.
4. Déconnectez-vous puis reconnectez-vous dans l’application.

Après toute modification des règles Firestore, déployez-les avec :

```sh
firebase deploy --only firestore:rules --project esm-times
```

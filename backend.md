# Spécification backend — ESM'Times

> Les comptes et les commandes fonctionnent déjà avec Firebase : voir
> « Déjà en place avec Firebase », comme le menu. Le reste (API, stock, créneaux,
> paiement automatique) est une spécification à préparer, pas encore implémentée.

## Déjà en place avec Firebase

L’application parle directement à Firebase Auth et à Firestore, sans serveur
intermédiaire. Les règles de [`firestore.rules`](./firestore.rules) contrôlent
chaque lecture et chaque écriture.

### `utilisateurs/{uid}`

| Champ | Contenu |
| --- | --- |
| `nom`, `email` | Identité du compte |
| `role` | `etudiant` ou `restaurateur` |
| `avatar` | Facultatif : code d’un emoji de `lib/models/avatar.dart` |
| `creeLe` | Heure du serveur |

Chacun ne lit que sa fiche et n’en modifie que `nom` et `avatar`. Un étudiant
peut la supprimer avec son compte. L’inscription impose `etudiant` ; le rôle
`restaurateur` s’attribue uniquement depuis la console Firebase.

### `commandes/{identifiant}`

| Champ | Contenu |
| --- | --- |
| `reference` | `ESM-` suivi de 5 caractères tirés au hasard par l’application |
| `identifiantEtudiant`, `nomEtudiant` | Étudiant connecté, vérifié par les règles |
| `titreOffre`, `articles` | Textes au moment de la commande |
| `montantTotalXof` | Entier |
| `moyenPaiement`, `statutPaiement`, `statutCommande` | Valeurs décrites plus bas |
| `referencePaiement` | Facultatif : référence du transfert saisie par l’étudiant |
| `creeLe`, `misAJourLe` | Heure du serveur |

Un étudiant ne lit que ses commandes ; le restaurateur les lit toutes et ne peut
modifier que leur statut, en suivant ces passages :

| Statut actuel | Statuts possibles |
| --- | --- |
| `ATTENTE_PAIEMENT` | `CONFIRMEE` (paiement reçu), `ANNULEE` |
| `CONFIRMEE` | `EN_PREPARATION`, `ANNULEE` |
| `EN_PREPARATION` | `PRETE`, `ANNULEE` |
| `PRETE` | `RECUPEREE` |

### Limites connues

- Le prix et les articles viennent de l’application : une version modifiée
  pourrait les falsifier. Il faut un serveur (par exemple Cloud Functions) qui
  recalcule le total avant une vraie mise en service.
- Le paiement mobile est manuel : l’étudiant envoie l’argent et saisit une
  `referencePaiement`, le restaurateur vérifie sur son téléphone puis confirme
  (`statutPaiement` passe à `PAYE`, `statutCommande` à `CONFIRMEE`). Le débit
  automatique demande un compte marchand et un serveur.
- Un remboursement se fait hors de l’application.
- L’unicité de `reference` n’est pas garantie ; l’identifiant du document, lui,
  est unique.
- L’écran du restaurateur charge les 200 dernières commandes, et celles des 30
  derniers jours pour les ventes.
- Le menu et les réglages sont dans `produits` et `parametres/cafeteria`. Seul le
  restaurateur les modifie (voir `firestore.rules`).

## Objectifs

Le backend devra fournir le catalogue et les offres, enregistrer les commandes,
déclencher et vérifier les paiements mobiles, puis exposer le statut de retrait
et l’historique de chaque étudiant. Le serveur est l’autorité pour les prix, le
stock, les références de commande et les changements de statut.

## Conventions

- Préfixe API proposé : `/api/v1`.
- JSON en `camelCase` avec des noms de champs français, en UTF-8 ; dates/heures
  retournées en ISO 8601 UTC.
- Devise : `XOF` (franc CFA), montants stockés comme entiers, jamais comme texte
  formaté (`1800`, pas `"1 800 F CFA"`).
- Fuseau de présentation des heures : `Africa/Dakar`.
- Identifiants techniques : UUID. `reference` est un numéro de commande lisible
  par l’étudiant, généré côté serveur (par exemple `ESM-1032`).
- Les noms d’en-têtes HTTP tels que `Authorization` et `Idempotency-Key` restent
  ceux imposés par leur protocole ; les valeurs et paramètres propres à l’API
  sont en français.

## Modèles de données proposés

### Produit

```json
{
  "identifiant": "uuid",
  "nom": "Croissant beurre",
  "categorie": "VIENNOISERIE",
  "prixUnitaireXof": 600,
  "urlImage": "https://api.example.sn/media/croissant.jpg",
  "estDisponible": true,
  "quantiteEnStock": 24,
  "misAJourLe": "2026-12-27T08:30:00Z"
}
```

`categorie` peut notamment valoir `PAIN`, `VIENNOISERIE`, `BOISSON`, `BISCUIT`
ou `DOUCEUR`. Les identifiants stables remplaceront les seuls noms présents
dans `api/produits.json`.

### Offre

```json
{
  "identifiant": "pause-complete",
  "titre": "Pause complète",
  "description": "Sandwich poulet + jus de bissap",
  "categorie": "MATIN",
  "articles": [
    { "identifiantProduit": "uuid-sandwich", "quantite": 1 },
    { "identifiantProduit": "uuid-bissap", "quantite": 1 }
  ],
  "prixXof": 1800,
  "prixReferenceXof": 2300,
  "debuteLe": "2026-12-01T00:00:00Z",
  "termineLe": "2027-01-01T00:00:00Z",
  "estDisponible": true
}
```

L’économie affichée est calculée côté serveur :
`prixReferenceXof - prixXof`. Une offre ne peut être commandée que si elle est
active et que ses produits sont disponibles.

### Commande

```json
{
  "identifiant": "uuid",
  "reference": "ESM-1032",
  "identifiantEtudiant": "uuid",
  "identifiantOffre": "pause-complete",
  "titreOffreAuMomentCommande": "Pause complète",
  "statutCommande": "ATTENTE_PAIEMENT",
  "moyenPaiement": "WAVE",
  "statutPaiement": "EN_ATTENTE",
  "devise": "XOF",
  "sousTotalXof": 2300,
  "remiseXof": 500,
  "montantTotalXof": 1800,
  "articles": [
    {
      "identifiantProduit": "uuid-sandwich",
      "nomAuMomentCommande": "Sandwich poulet",
      "quantite": 1,
      "prixUnitaireXof": 1500
    },
    {
      "identifiantProduit": "uuid-bissap",
      "nomAuMomentCommande": "Jus de bissap",
      "quantite": 1,
      "prixUnitaireXof": 800
    }
  ],
  "creeLe": "2026-12-27T09:42:00Z",
  "misAJourLe": "2026-12-27T09:42:00Z",
  "creneauRetrait": {
    "identifiant": "uuid-creneau",
    "debuteLe": "2026-12-27T10:00:00Z",
    "termineLe": "2026-12-27T10:15:00Z"
  }
}
```

Les lignes conservent un instantané du nom et du prix au moment de la commande,
afin que les commandes passées restent correctes si le catalogue change.
`identifiantEtudiant` provient de la session authentifiée ; le client ne peut
pas choisir un autre étudiant.

### Paiement

```json
{
  "identifiant": "uuid",
  "identifiantCommande": "uuid",
  "prestataire": "WAVE",
  "statutPaiement": "EN_ATTENTE",
  "montantXof": 1800,
  "referencePrestataire": null,
  "urlPaiement": null,
  "creeLe": "2026-12-27T09:42:00Z",
  "payeLe": null
}
```

Valeurs proposées :

- `moyenPaiement` : `WAVE`, `ORANGE_MONEY`, `SUR_PLACE`.
- `statutPaiement` : `EN_ATTENTE`, `PAYE`, `ECHEC`, `ANNULE`,
  `A_REGLER_SUR_PLACE`, `REMBOURSE`.
- `statutCommande` : `ATTENTE_PAIEMENT`, `CONFIRMEE`, `EN_PREPARATION`,
  `PRETE`, `RECUPEREE`, `ANNULEE`.

Pour `SUR_PLACE`, la commande peut passer à `CONFIRMEE` avec le paiement
`A_REGLER_SUR_PLACE`. Pour Wave ou Orange Money, elle reste
`ATTENTE_PAIEMENT` jusqu’à la confirmation serveur du prestataire ; elle ne
doit pas être envoyée en préparation avant cette confirmation.

## Endpoints proposés

Toutes les réponses d’objet utilisent l’enveloppe `{ "donnees": ... }`. Les
routes étudiant nécessitent `Authorization: Bearer <jetonAcces>`.

| Méthode et route | Utilité |
| --- | --- |
| `GET /api/v1/produits` | Consulter les produits disponibles |
| `GET /api/v1/offres?categorie=MATIN` | Lister les offres actives, éventuellement filtrées |
| `GET /api/v1/creneaux-retrait?date=2026-12-27` | Lister les créneaux ouverts et les places restantes |
| `POST /api/v1/commandes` | Valider une offre et créer une commande |
| `GET /api/v1/commandes/en-cours` | Récupérer la commande active, ou `donnees: null` |
| `GET /api/v1/commandes/{identifiant}` | Lire le détail et le statut d’une commande appartenant à l’étudiant |
| `GET /api/v1/commandes?statut=RECUPEREE&curseur=…&limite=20` | Parcourir l’historique paginé |
| `POST /api/v1/commandes/{identifiant}/session-paiement` | Créer une session Wave ou Orange Money |
| `POST /api/v1/commandes/{identifiant}/annulation` | Annuler si le statut et les règles le permettent |
| `POST /api/v1/webhooks/paiements/{prestataire}` | Recevoir les événements signés du prestataire |

### Création d’une commande

Requête `POST /api/v1/commandes` :

```json
{
  "identifiantOffre": "pause-complete",
  "moyenPaiement": "WAVE",
  "identifiantCreneauRetrait": "uuid-creneau",
  "quantite": 1
}
```

Le client n’envoie pas de prix. Le serveur relit l’offre et les tarifs, vérifie
le stock et le créneau, recalcule le total et crée les instantanés de lignes.
Exiger l’en-tête `Idempotency-Key` afin qu’un nouvel essai réseau ne crée pas
deux commandes.

La réponse contient la commande. Pour `SUR_PLACE`, elle contient le statut
`CONFIRMEE` et `A_REGLER_SUR_PLACE`. Pour Wave ou Orange Money, l’application
demande ensuite une session de paiement ; cette réponse fournit une URL de
paiement éphémère. Le client ouvre cette URL, puis relit la commande via
`GET /api/v1/commandes/{identifiant}`. Le retour navigateur/app n’est pas une
preuve de paiement : seul le webhook vérifié met le paiement à `PAYE` et la
commande à `CONFIRMEE`.

### Erreurs

Format proposé :

```json
{
  "erreur": {
    "code": "OFFRE_INDISPONIBLE",
    "message": "Cette offre n’est plus disponible.",
    "champs": {}
  },
  "identifiantRequete": "uuid"
}
```

Codes HTTP usuels : `400` requête invalide, `401` non authentifié, `403` accès
interdit, `404` introuvable, `409` stock/créneau modifié ou conflit d’état,
`422` validation métier, `429` limite de requêtes, `5xx` erreur serveur.

## Tables relationnelles indicatives

- `etudiants` : identité applicative et identifiant du campus fourni par le
  système d’authentification.
- `produits` : catalogue, catégorie, prix, disponibilité, stock, image.
- `offres` : titre, dates d’activité, statut et prix promotionnel.
- `articles_offres` : relation offre-produit et quantité incluse.
- `creneaux_retrait` : horaires, capacité et places restantes.
- `commandes` : étudiant, référence, statut, moyen de paiement, total, créneau.
- `articles_commande` : lignes et instantanés de nom/prix/quantité.
- `paiements` : prestataire, montant, statut et références externes.
- `evenements_webhook_paiement` : identifiant événement fournisseur unique
  pour déduplication et audit.

La réservation du stock et du créneau doit être transactionnelle. Le serveur
doit également limiter les transitions d’état aux changements autorisés
(par exemple `PRETE` vers `RECUPEREE`, jamais l’inverse).

## Variables d’environnement à prévoir

### Application mobile

| Variable | Rôle |
| --- | --- |
| `URL_BASE_API` | URL HTTPS du backend par environnement, injectée au build (par exemple via `--dart-define`) ; ce n’est pas un secret |

### Backend

| Variable | Rôle |
| --- | --- |
| `ENVIRONNEMENT_APP` | Environnement (`developpement`, `recette`, `production`) |
| `PORT_ECOUTE` | Port d’écoute |
| `URL_BASE_DONNEES` | Connexion à la base ; secret de déploiement |
| `EMETTEUR_JETON` / `AUDIENCE_JETON` | Vérification des jetons d’identité étudiante |
| `URL_API_PUBLIQUE` | URL publique pour construire les URLs de callback |
| `CODE_DEVISE` | `XOF` |
| `FUSEAU_HORAIRE` | `Africa/Dakar` pour les règles et horaires de retrait |
| `PREFIXE_REFERENCE_COMMANDE` | Préfixe des références lisibles, par exemple `ESM` |
| `TAILLE_PAGE_PAR_DEFAUT` / `TAILLE_PAGE_MAX` | Bornes de pagination |
| `DUREE_SESSION_PAIEMENT_MINUTES` | Durée de validité d’une session de paiement |
| `DELAI_COMMANDE_AVANT_CRENEAU_MINUTES` | Délai minimal de réservation avant le créneau |

### Secrets des prestataires

Noms indicatifs, à ajuster aux contrats/API réellement retenus :

- Wave : `WAVE_IDENTIFIANT_MARCHAND`, `WAVE_CLE_API`,
  `WAVE_SECRET_SIGNATURE_NOTIFICATION`.
- Orange Money : `ORANGE_MONEY_IDENTIFIANT_CLIENT`,
  `ORANGE_MONEY_SECRET_CLIENT`, `ORANGE_MONEY_SECRET_NOTIFICATION`.
- `URL_RETOUR_PAIEMENT` : URL HTTPS de retour vers l’application après le
  parcours fournisseur.

Ces secrets restent exclusivement côté serveur (gestionnaire de secrets ou
variables d’environnement du déploiement), jamais dans Flutter, Git, ni dans
une réponse API au mobile.

## Sécurité et intégrité des paiements

- Vérifier l’identité de l’étudiant et l’appartenance de chaque commande à son
  compte pour chaque lecture ou annulation.
- Ne jamais faire confiance aux prix, au total, au statut ni à
  `identifiantEtudiant` envoyés par le client.
- Vérifier signature, montant, devise, référence et unicité de chaque webhook ;
  traiter les événements de façon idempotente.
- Ne jamais déclarer un paiement réussi à partir du seul retour mobile.
- Ne pas conserver PIN, OTP, mot de passe de portefeuille ou identifiants de
  paiement dans l’application ou la base.
- Utiliser HTTPS, journaliser les changements de statut et limiter les
  tentatives de création/session de paiement.

## Correspondance avec l’application actuelle

| Application actuelle | Remplacement backend |
| --- | --- |
| Formules définies dans `PageOffres` | `GET /api/v1/offres` |
| Commandes écrites directement dans Firestore | `POST /api/v1/commandes`, avec prix recalculé par le serveur |
| Numéro `ESM-…` tiré au hasard par l’application | `reference` générée et garantie unique par le serveur |
| Statut paiement mobile affiché comme en attente | Session fournisseur + webhook signé + relecture de commande |
| Résumé et lignes codés dans `PageHistorique` | `GET /api/v1/commandes` paginé et agrégats calculés côté serveur |

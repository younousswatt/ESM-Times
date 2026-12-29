/// Avatars proposés dans le profil. Firestore garde seulement le code : pour en
/// ajouter un, compléter aussi la liste `avatarValide` de `firestore.rules`.
abstract class Avatar {
  static const emojis = <String, String>{
    'lion': '🦁',
    'panda': '🐼',
    'renard': '🦊',
    'chat': '🐱',
    'tortue': '🐢',
    'hibou': '🦉',
    'robot': '🤖',
    'fusee': '🚀',
    'etoile': '⭐',
    'lapin': '🐰',
    'dragon': '🐲',
    'pizza': '🍕',
    'cafe': '☕',
    'croissant': '🥐',
    'burger': '🍔',
  };
}

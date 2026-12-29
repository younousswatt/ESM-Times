abstract class Validateurs {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? nom(String? valeur) {
    final nom = valeur?.trim() ?? '';
    if (nom.isEmpty) return 'Saisis ton nom.';
    if (nom.length > 80) return 'Ce nom est trop long.';
    return null;
  }

  static String? email(String? valeur) {
    final email = valeur?.trim() ?? '';
    if (email.isEmpty) return 'Saisis ton adresse e-mail.';
    if (!_email.hasMatch(email)) {
      return 'Cette adresse e-mail n’est pas valide.';
    }
    return null;
  }

  static String? motDePasse(String? valeur) =>
      (valeur ?? '').isEmpty ? 'Saisis ton mot de passe.' : null;

  /// Firebase refuse les mots de passe de moins de 6 caractères.
  static String? nouveauMotDePasse(String? valeur) =>
      (valeur ?? '').length < 6 ? 'Choisis au moins 6 caractères.' : null;
}

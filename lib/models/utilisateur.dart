enum Role { etudiant, restaurateur }

class Utilisateur {
  const Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    this.avatar,
  });

  factory Utilisateur.depuisDonnees(String id, Map<String, dynamic> donnees) {
    return Utilisateur(
      id: id,
      nom: donnees['nom'] as String? ?? '',
      email: donnees['email'] as String? ?? '',
      // Un rôle absent ou inconnu ne donne aucun droit particulier.
      role: donnees['role'] == Role.restaurateur.name
          ? Role.restaurateur
          : Role.etudiant,
      avatar: donnees['avatar'] as String?,
    );
  }

  final String id;
  final String nom;
  final String email;
  final Role role;

  /// Code d'un des `Avatar.emojis`, ou `null` pour afficher l'initiale.
  final String? avatar;

  bool get estRestaurateur => role == Role.restaurateur;

  // Deux profils identiques sont égaux : l'écran n'est pas redessiné pour rien.
  @override
  bool operator ==(Object other) =>
      other is Utilisateur &&
      other.id == id &&
      other.nom == nom &&
      other.email == email &&
      other.role == role &&
      other.avatar == avatar;

  @override
  int get hashCode => Object.hash(id, nom, email, role, avatar);
}

class Produit {
  const Produit({
    this.id = '',
    required this.nom,
    required this.categorie,
    required this.prixXof,
    required this.image,
    this.disponible = true,
  });

  factory Produit.depuisDonnees(String id, Map<String, dynamic> donnees) =>
      Produit(
        id: id,
        nom: donnees['nom'] as String? ?? '',
        categorie: donnees['categorie'] as String? ?? categories.first,
        prixXof: (donnees['prix'] as num?)?.toInt() ?? 0,
        image: donnees['image'] as String? ?? '',
        disponible: donnees['disponible'] as bool? ?? true,
      );

  /// Dans l'ordre d'affichage du menu.
  static const categories = [
    'Pains',
    'Viennoiseries',
    'Boissons',
    'Biscuits',
    'Douceurs',
  ];

  /// Photos de `assets/images` proposées pour un produit.
  static const images = [
    'sandwich_viande.jpeg',
    'sandwich_viande2.jpeg',
    'sandwich_foie.jpeg',
    'sandwich_foie2.jpeg',
    'sandwich_petit_pois.jpeg',
    'sandwich_macaroni.jpeg',
    'pain_omelette.jpeg',
    'croissant.jpeg',
    'pain_chocolat.jpeg',
    'beignets.jpeg',
    'bissap.jpeg',
    'coca_cola.jpeg',
    'sprite.jpeg',
    'fanta.jpeg',
    'eau_bouteille.jpeg',
    'eau_sachet.jpeg',
    'biscream.jpeg',
    'ikram.jpeg',
    'bonbons.jpeg',
    'chewing_gums.jpeg',
  ];

  final String id;
  final String nom;
  final String categorie;
  final int prixXof;
  final String image;
  final bool disponible;

  Map<String, dynamic> get donnees => {
    'nom': nom,
    'categorie': categorie,
    'prix': prixXof,
    'image': image,
    'disponible': disponible,
  };
}

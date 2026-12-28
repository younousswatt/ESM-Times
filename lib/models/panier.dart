// TODO Implement this library.// La liste des produits ajoutés par l'étudiant.
// Chaque produit a un nom, une catégorie et un prix.
final List<Map<String, dynamic>> panier = [];

// Calcule le prix total du panier
int total() {
  int somme = 0; // on commence à zéro
  for (final produit in panier) {
    somme += produit['prix'] as int; // on ajoute chaque prix
  }
  return somme;
}
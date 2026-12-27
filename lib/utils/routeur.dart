import 'package:esmtimes/pages/page_accueil.dart';
import 'package:esmtimes/pages/page_contact.dart';
import 'package:esmtimes/pages/page_offres.dart';
import 'package:esmtimes/pages/page_panier.dart';
import 'package:esmtimes/pages/page_produit.dart';
import 'package:esmtimes/pages/page_profil.dart';


abstract class Routeur {
  static const routeAccueil = '/page-accueil';
  static const routeContact = '/page-contact';
  static const routeProduits = '/page-produit';
  static const routePanier = '/page-panier';
  static const routeProfil = '/page-profil';
  static const routeOffres = '/page-offres';

  static final routes = {
    routeAccueil: (context) => const PageAccueil(),
    routeContact: (context) => const PageContact(),
    routeProduits: (context) => const PageProduit(),
    routePanier: (context) => const PagePanier(),
    routeProfil: (context) => const PageProfil(),
    routeOffres: (context) => const PageOffres(),
  };
} 
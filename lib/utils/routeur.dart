import 'package:app_boutique_api/pages/page_accueil.dart';
import 'package:app_boutique_api/pages/page_contact.dart';
import 'package:app_boutique_api/pages/page_produit.dart';

abstract class Routeur {
  static const routeAccueil = '/page-accueil';
  static const routeContact = '/page-contact';
  static const routeProduits = '/page-produit';

  static final routes = {
    routeAccueil: (context) => const PageAccueil(),
    routeContact: (context) => const PageContact(),
    routeProduits: (context) => const PageProduit(),
  };
}
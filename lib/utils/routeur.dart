import 'package:esmtimes/pages/page_accueil.dart';
import 'package:esmtimes/pages/page_historique.dart';
import 'package:esmtimes/pages/page_offres.dart';
import 'package:esmtimes/pages/page_suivi.dart';


abstract class Routeur {
  static const routeAccueil = '/page-accueil';
  static const routeOffres = '/page-offres';
  static const routeSuivi = '/page-suivi';
  static const routeHistorique = '/page-historique';

  static final routes = {
    routeAccueil: (context) => const PageAccueil(),
    routeOffres: (context) => const PageOffres(),
    routeSuivi: (context) => const PageSuivi(),
    routeHistorique: (context) => const PageHistorique(),
  };
}
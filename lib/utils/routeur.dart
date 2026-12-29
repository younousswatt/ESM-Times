import 'package:esmtimes/components/acces_reserve.dart';
import 'package:esmtimes/models/utilisateur.dart';
import 'package:esmtimes/pages/page_a_propos.dart';
import 'package:esmtimes/pages/page_accueil.dart';
import 'package:esmtimes/pages/page_cgu.dart';
import 'package:esmtimes/pages/page_connexion.dart';
import 'package:esmtimes/pages/page_historique.dart';
import 'package:esmtimes/pages/page_inscription.dart';
import 'package:esmtimes/pages/page_modifier_profil.dart';
import 'package:esmtimes/pages/page_offres.dart';
import 'package:esmtimes/pages/page_profil.dart';
import 'package:esmtimes/pages/page_restaurateur.dart';
import 'package:esmtimes/pages/page_suivi.dart';
import 'package:esmtimes/pages/page_supprimer_compte.dart';
import 'package:material_ui/material_ui.dart';

abstract class Routeur {
  static const routeConnexion = '/page-connexion';
  static const routeInscription = '/page-inscription';
  static const routeAccueil = '/page-accueil';
  static const routeOffres = '/page-offres';
  static const routeSuivi = '/page-suivi';
  static const routeHistorique = '/page-historique';
  static const routeProfil = '/page-profil';
  static const routeModifierProfil = '/page-modifier-profil';
  static const routeSupprimerCompte = '/page-supprimer-compte';
  static const routeCgu = '/page-cgu';
  static const routeAPropos = '/page-a-propos';
  static const routeRestaurateur = '/page-restaurateur';

  static final routes = <String, WidgetBuilder>{
    routeConnexion: (context) => const PageConnexion(),
    routeInscription: (context) => const PageInscription(),
    routeCgu: (context) => const PageCgu(),
    routeAPropos: (context) => const PageAPropos(),
    routeAccueil: _reserver(Role.etudiant, const PageAccueil()),
    routeOffres: _reserver(Role.etudiant, const PageOffres()),
    routeSuivi: _reserver(Role.etudiant, const PageSuivi()),
    routeHistorique: _reserver(Role.etudiant, const PageHistorique()),
    routeProfil: _reserver(Role.etudiant, const PageProfil()),
    routeModifierProfil: _reserver(
      Role.etudiant,
      const PageModifierProfil(),
    ),
    routeSupprimerCompte: _reserver(
      Role.etudiant,
      const PageSupprimerCompte(),
    ),
    routeRestaurateur: _reserver(Role.restaurateur, const PageRestaurateur()),
  };

  static WidgetBuilder _reserver(Role role, Widget page) =>
      (context) => AccesReserve(role: role, child: page);
}

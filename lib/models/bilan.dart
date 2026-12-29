import 'package:esmtimes/models/commande.dart';

enum Periode {
  jour('Aujourd’hui', 1),
  semaine('7 jours', 7),
  mois('30 jours', 30);

  const Periode(this.libelle, this.jours);

  final String libelle;
  final int jours;

  /// Premier jour de la période, à minuit.
  DateTime debut(DateTime maintenant) => DateTime(
    maintenant.year,
    maintenant.month,
    maintenant.day - (jours - 1),
  );
}

/// Une barre du graphique : une heure ou un jour.
typedef Tranche = ({String repere, String detail, int montantXof});

/// Résultats de la cafétéria sur une période.
class Bilan {
  Bilan(List<Commande> commandes, this.periode, this.maintenant)
    : commandes = commandes
          .where((c) => !c.creeLe.isBefore(periode.debut(maintenant)))
          .toList();

  final Periode periode;
  final DateTime maintenant;
  final List<Commande> commandes;

  late final List<Commande> encaissees = commandes
      .where((c) => c.encaissee)
      .toList();

  late final int totalXof = _somme(encaissees);

  int get panierMoyenXof =>
      encaissees.isEmpty ? 0 : (totalXof / encaissees.length).round();

  int totalPar(ModePaiement mode) =>
      _somme(encaissees.where((c) => c.modePaiement == mode));

  /// Produits les plus vendus, le meilleur en premier.
  List<(String, int)> get meilleursProduits {
    final quantites = <String, int>{};
    for (final (nom, quantite) in encaissees.expand((c) => c.lignes)) {
      quantites[nom] = (quantites[nom] ?? 0) + quantite;
    }
    final classement = [for (final e in quantites.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return classement.take(5).toList();
  }

  List<Tranche> get tranches =>
      periode == Periode.jour ? _parHeure() : _parJour();

  List<Tranche> _parHeure() {
    // De 8 h à 18 h, ou plus si des commandes sont arrivées avant ou après.
    var debut = 8;
    var fin = 18;
    for (final c in encaissees) {
      if (c.creeLe.hour < debut) debut = c.creeLe.hour;
      if (c.creeLe.hour > fin) fin = c.creeLe.hour;
    }
    return [
      for (var h = debut; h <= fin; h++)
        (
          repere: (h - debut).isEven ? '$h h' : '',
          detail: 'De $h h à ${h + 1} h',
          montantXof: _somme(encaissees.where((c) => c.creeLe.hour == h)),
        ),
    ];
  }

  List<Tranche> _parJour() {
    final debut = periode.debut(maintenant);
    final pas = periode == Periode.semaine ? 1 : 5;
    return [
      for (var i = 0; i < periode.jours; i++)
        if (DateTime(debut.year, debut.month, debut.day + i) case final jour)
          (
            // Le repère d'aujourd'hui, à droite, est toujours affiché.
            repere: (periode.jours - 1 - i) % pas == 0 ? _date(jour) : '',
            detail: 'Le ${_date(jour)}',
            montantXof: _somme(
              encaissees.where(
                (c) =>
                    c.creeLe.year == jour.year &&
                    c.creeLe.month == jour.month &&
                    c.creeLe.day == jour.day,
              ),
            ),
          ),
    ];
  }

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

  static int _somme(Iterable<Commande> commandes) =>
      commandes.fold(0, (total, c) => total + c.montantXof);
}

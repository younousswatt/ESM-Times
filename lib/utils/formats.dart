abstract class Formats {
  /// `1800` devient `1 800 F CFA`.
  static String xof(int montant) {
    final chiffres = montant.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ' ',
    );
    return '$chiffres F CFA';
  }

  /// `09:42` aujourd'hui, `27/12 à 09:42` pour un autre jour.
  static String moment(DateTime date) {
    String deux(int n) => n.toString().padLeft(2, '0');
    final heure = '${deux(date.hour)}:${deux(date.minute)}';
    if (memeJour(date, DateTime.now())) return heure;
    return '${deux(date.day)}/${deux(date.month)} à $heure';
  }

  static bool memeJour(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

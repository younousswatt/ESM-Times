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

  /// `8 min`, `2 h 05`, `3 j`.
  static String duree(Duration duree) {
    if (duree.inMinutes < 1) return 'à l’instant';
    if (duree.inHours < 1) return '${duree.inMinutes} min';
    if (duree.inDays >= 1) return '${duree.inDays} j';
    final minutes = (duree.inMinutes % 60).toString().padLeft(2, '0');
    return '${duree.inHours} h $minutes';
  }

  static bool memeJour(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

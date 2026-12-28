abstract class Formats {
  /// `1800` devient `1 800 F CFA`.
  static String xof(int montant) {
    final chiffres = montant.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ' ',
    );
    return '$chiffres F CFA';
  }

  static bool memeJour(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

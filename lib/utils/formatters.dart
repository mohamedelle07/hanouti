/// Fonctions de mise en forme des prix et des dates (sans dépendance externe).
library;

/// Sépare les milliers par un espace : 4532 -> « 4 532 ».
String _groupThousands(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write(' ');
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}

/// Prix en dinars avec les millimes : 16.5 -> « 16,500 DT ».
String formatPrice(double value) {
  final millimes = (value * 1000).round();
  final sign = millimes < 0 ? '-' : '';
  final dinars = millimes.abs() ~/ 1000;
  final rest = (millimes.abs() % 1000).toString().padLeft(3, '0');
  return '$sign${_groupThousands(dinars)},$rest DT';
}

/// Prix arrondi au dinar, pour les grands montants : 4532.75 -> « 4 533 DT ».
String formatCompactPrice(double value) => '${_groupThousands(value.round())} DT';

String _twoDigits(int n) => n.toString().padLeft(2, '0');

/// Date au format jj/mm/aaaa.
String formatDate(DateTime date) =>
    '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year}';

/// Date et heure : « 05/12/2026 à 21:37 ».
String formatDateTime(DateTime date) =>
    '${formatDate(date)} à ${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';

/// Durée écoulée en mots simples : « il y a 3 h », « hier »...
String formatTimeAgo(DateTime date, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(date);
  if (diff.inMinutes < 1) return "à l'instant";
  if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'il y a ${diff.inHours} h';
  if (diff.inDays == 1) return 'hier';
  return 'il y a ${diff.inDays} jours';
}

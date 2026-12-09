/// Modèle d'un fournisseur (grossiste, distributeur...).
class Supplier {
  const Supplier({
    required this.id,
    required this.name,
    required this.contactName,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String contactName;
  final String phone;
  final String email;
  final String address;
  final String city;

  /// Coordonnées GPS utilisées pour ouvrir Google Maps.
  final double latitude;
  final double longitude;

  /// Initiales affichées dans l'avatar (ex. « Grossiste El Amen » -> « GE »).
  String get initials {
    final words = name.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first[0].toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }
}

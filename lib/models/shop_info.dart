/// Type de commerce choisi sur l'écran d'accueil.
enum ShopType {
  epicerie('Épicerie'),
  superette('Superette'),
  librairie('Librairie'),
  droguerie('Droguerie');

  const ShopType(this.label);

  final String label;
}

/// Informations saisies sur l'écran d'accueil.
///
/// Cet objet est transmis à l'écran principal comme argument de la route
/// nommée '/home' (voir WelcomeScreen et HomeScreen).
class ShopInfo {
  const ShopInfo({
    required this.managerName,
    required this.shopName,
    required this.shopType,
    this.alertsEnabled = true,
  });

  /// Valeurs par défaut, utilisées si l'écran principal est ouvert sans arguments.
  factory ShopInfo.demo() => const ShopInfo(
        managerName: 'Gérant',
        shopName: 'Ma boutique',
        shopType: ShopType.epicerie,
      );

  final String managerName;
  final String shopName;
  final ShopType shopType;
  final bool alertsEnabled;

  /// Premier mot du nom du gérant, pour le message de bienvenue.
  String get firstName => managerName.trim().split(' ').first;
}

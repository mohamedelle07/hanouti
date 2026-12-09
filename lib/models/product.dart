/// Modèle métier d'un produit du stock.
///
/// Cette classe ne dépend pas de Flutter : elle ne contient que des données
/// et des calculs (valeur du stock, marge, état du stock...).
library;

/// Catégories de produits proposées dans l'application.
enum ProductCategory {
  alimentation('Alimentation'),
  boissons('Boissons'),
  hygiene('Hygiène'),
  entretien('Entretien'),
  papeterie('Papeterie');

  const ProductCategory(this.label);

  /// Libellé affiché à l'utilisateur.
  final String label;
}

/// Unité de vente d'un produit.
enum ProductUnit {
  piece('Pièce', 'pcs'),
  kg('Kilo', 'kg'),
  litre('Litre', 'L');

  const ProductUnit(this.label, this.symbol);

  final String label;
  final String symbol;
}

/// État du stock d'un produit, calculé à partir de sa quantité.
enum StockStatus {
  ok('En stock'),
  low('Stock faible'),
  outOfStock('Rupture');

  const StockStatus(this.label);

  final String label;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.purchasePrice,
    required this.salePrice,
    required this.quantity,
    required this.minQuantity,
    required this.supplierId,
    required this.imagePath,
    required this.updatedAt,
    this.alertEnabled = true,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final ProductCategory category;
  final ProductUnit unit;

  /// Prix d'achat unitaire, en dinars tunisiens (DT).
  final double purchasePrice;

  /// Prix de vente unitaire, en dinars tunisiens (DT).
  final double salePrice;

  /// Quantité actuellement en stock.
  final int quantity;

  /// Seuil d'alerte : à partir de cette quantité, le produit est à commander.
  final int minQuantity;

  final String supplierId;

  /// Chemin de l'image locale (déclarée dans pubspec.yaml).
  final String imagePath;
  final DateTime updatedAt;
  final bool alertEnabled;
  final bool isFavorite;

  bool get isOutOfStock => quantity <= 0;

  StockStatus get status {
    if (isOutOfStock) return StockStatus.outOfStock;
    if (alertEnabled && quantity <= minQuantity) {
      return StockStatus.low;
    }
    return StockStatus.ok;
  }

  /// Vrai si le produit doit apparaître dans la liste de réapprovisionnement.
  bool get needsRestock => status != StockStatus.ok;

  /// Valeur du stock au prix d'achat.
  double get stockValue => quantity * purchasePrice;

  /// Marge unitaire (prix de vente - prix d'achat).
  double get margin => salePrice - purchasePrice;

  /// Taux de marge en pourcentage du prix d'achat.
  double get marginRate => purchasePrice == 0 ? 0 : margin / purchasePrice * 100;

  /// Quantité proposée pour la commande : remonter à deux fois le seuil.
  int get suggestedOrder {
    final target = minQuantity * 2 - quantity;
    return target > 0 ? target : 1;
  }

  /// Crée une copie du produit en ne changeant que les champs donnés.
  /// Les objets Product sont immuables : on ne modifie jamais un produit,
  /// on en crée une nouvelle version.
  Product copyWith({
    String? name,
    ProductCategory? category,
    ProductUnit? unit,
    double? purchasePrice,
    double? salePrice,
    int? quantity,
    int? minQuantity,
    String? supplierId,
    String? imagePath,
    DateTime? updatedAt,
    bool? alertEnabled,
    bool? isFavorite,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      quantity: quantity ?? this.quantity,
      minQuantity: minQuantity ?? this.minQuantity,
      supplierId: supplierId ?? this.supplierId,
      imagePath: imagePath ?? this.imagePath,
      updatedAt: updatedAt ?? this.updatedAt,
      alertEnabled: alertEnabled ?? this.alertEnabled,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

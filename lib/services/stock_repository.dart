import '../data/sample_data.dart';
import '../models/product.dart';
import '../models/shop_info.dart';
import '../models/stock_movement.dart';
import '../models/supplier.dart';
import '../utils/formatters.dart';

/// Source unique des données de l'application (dépôt en mémoire).
///
/// Les écrans ne modifient jamais les listes directement : ils appellent les
/// méthodes ci-dessous, puis `setState()` pour redessiner l'interface.
/// Les données sont perdues à la fermeture de l'application (pas de base de
/// données dans cette version).
class StockRepository {
  StockRepository._() {
    reset();
  }

  /// Instance unique partagée par tous les écrans (patron Singleton).
  static final StockRepository instance = StockRepository._();

  final List<Product> _products = [];
  final List<Supplier> _suppliers = [];
  final List<StockMovement> _movements = [];
  int _counter = 0;

  /// Recharge les données. Les fournisseurs sont toujours chargés ;
  /// les produits et l'historique seulement si [withSampleProducts] est vrai.
  void reset({bool withSampleProducts = true}) {
    _suppliers
      ..clear()
      ..addAll(SampleData.suppliers());
    _products.clear();
    _movements.clear();
    if (withSampleProducts) {
      _products.addAll(SampleData.products());
      _movements.addAll(SampleData.movements());
    }
  }

  // ---------------------------------------------------------------------------
  // Lecture
  // ---------------------------------------------------------------------------

  List<Product> get products => List.unmodifiable(_products);
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);

  Product? productById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Supplier supplierById(String id) =>
      _suppliers.firstWhere((s) => s.id == id, orElse: () => _suppliers.first);

  List<Product> productsOf(String supplierId) =>
      _products.where((p) => p.supplierId == supplierId).toList();

  /// Historique d'un produit, du plus récent au plus ancien.
  List<StockMovement> movementsOf(String productId) {
    final list = _movements.where((m) => m.productId == productId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<StockMovement> recentMovements({int limit = 5}) {
    final list = [..._movements]..sort((a, b) => b.date.compareTo(a.date));
    return list.take(limit).toList();
  }

  /// Produits en stock faible ou en rupture, les plus urgents d'abord.
  List<Product> get restockList {
    final list = _products.where((p) => p.needsRestock).toList();
    list.sort((a, b) => a.quantity.compareTo(b.quantity));
    return list;
  }

  double get totalStockValue =>
      _products.fold<double>(0, (sum, p) => sum + p.stockValue);

  /// Valeur du stock par catégorie (pour le graphique du tableau de bord).
  Map<ProductCategory, double> valueByCategory() {
    final values = {for (final c in ProductCategory.values) c: 0.0};
    for (final p in _products) {
      values[p.category] = values[p.category]! + p.stockValue;
    }
    return values;
  }

  // ---------------------------------------------------------------------------
  // Écriture
  // ---------------------------------------------------------------------------

  /// Identifiant unique simple, ex. « p1733412345678-3 ».
  String nextId(String prefix) =>
      '$prefix${DateTime.now().millisecondsSinceEpoch}-${_counter++}';

  void addProduct(Product product) {
    _products.insert(0, product);
    if (product.quantity > 0) {
      _movements.add(StockMovement(
        id: nextId('m'),
        productId: product.id,
        type: MovementType.entree,
        quantity: product.quantity,
        date: DateTime.now(),
        note: 'Stock initial',
      ));
    }
  }

  void updateProduct(Product product) {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) _products[index] = product;
  }

  /// Supprime un produit et renvoie sa position (pour pouvoir l'annuler).
  int removeProduct(String id) {
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1) _products.removeAt(index);
    return index;
  }

  /// Remet un produit supprimé à sa place (bouton « Annuler »).
  void restoreProduct(Product product, int index) {
    if (productById(product.id) != null) return;
    final safeIndex = index < 0 || index > _products.length ? 0 : index;
    _products.insert(safeIndex, product);
  }

  Product toggleFavorite(String id) {
    final product = productById(id)!;
    final updated = product.copyWith(isFavorite: !product.isFavorite);
    updateProduct(updated);
    return updated;
  }

  /// Enregistre un mouvement et met à jour la quantité du produit.
  Product applyMovement(StockMovement movement) {
    final product = productById(movement.productId)!;
    final newQuantity = product.quantity + movement.signedQuantity;
    final updated = product.copyWith(
      quantity: newQuantity < 0 ? 0 : newQuantity,
      updatedAt: movement.date,
    );
    updateProduct(updated);
    _movements.add(movement);
    return updated;
  }

  /// Fixe une quantité exacte en créant le mouvement correspondant.
  Product setQuantity(String productId, int newQuantity, {required String note}) {
    final product = productById(productId)!;
    final difference = newQuantity - product.quantity;
    if (difference == 0) return product;
    return applyMovement(StockMovement(
      id: nextId('m'),
      productId: productId,
      type: difference > 0 ? MovementType.entree : MovementType.sortie,
      quantity: difference.abs(),
      date: DateTime.now(),
      note: note,
    ));
  }

  // ---------------------------------------------------------------------------
  // Textes à partager
  // ---------------------------------------------------------------------------

  String productSheet(Product product) {
    final supplier = supplierById(product.supplierId);
    return [
      product.name,
      'Catégorie : ${product.category.label}',
      'Stock : ${product.quantity} ${product.unit.symbol} (${product.status.label})',
      'Prix de vente : ${formatPrice(product.salePrice)} / ${product.unit.symbol}',
      'Fournisseur : ${supplier.name} (${supplier.phone})',
      '',
      'Envoyé depuis Hanouti',
    ].join('\n');
  }

  String stockReport(ShopInfo shop) {
    final buffer = StringBuffer()
      ..writeln('Rapport de stock - ${shop.shopName}')
      ..writeln('Date : ${formatDateTime(DateTime.now())}')
      ..writeln('Produits : ${_products.length}')
      ..writeln('Valeur du stock : ${formatPrice(totalStockValue)}');
    final toOrder = restockList;
    if (toOrder.isEmpty) {
      buffer.writeln('\nAucun produit à commander.');
    } else {
      buffer.writeln('\nÀ commander (${toOrder.length}) :');
      for (final p in toOrder) {
        buffer.writeln('- ${p.name} : ${p.quantity} ${p.unit.symbol} '
            '(seuil ${p.minQuantity})');
      }
    }
    buffer.write('\n${shop.managerName}');
    return buffer.toString();
  }
}

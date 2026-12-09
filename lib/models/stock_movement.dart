/// Type de mouvement : une entrée augmente le stock, une sortie le diminue.
enum MovementType {
  entree('Entrée'),
  sortie('Sortie');

  const MovementType(this.label);

  final String label;
}

/// Un mouvement de stock (livraison, vente, perte, inventaire...).
class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
    this.note = '',
  });

  final String id;
  final String productId;
  final MovementType type;

  /// Quantité toujours positive ; le signe est donné par [type].
  final int quantity;
  final DateTime date;
  final String note;

  bool get isEntry => type == MovementType.entree;

  /// +quantité pour une entrée, -quantité pour une sortie.
  int get signedQuantity => isEntry ? quantity : -quantity;
}

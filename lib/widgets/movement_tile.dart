import 'package:material_ui/material_ui.dart';

import '../models/stock_movement.dart';
import '../utils/formatters.dart';

/// Ligne d'historique : entrée (vert) ou sortie (orange).
class MovementTile extends StatelessWidget {
  const MovementTile({
    super.key,
    required this.movement,
    required this.unitSymbol,
    this.productName,
  });

  final StockMovement movement;
  final String unitSymbol;

  /// Nom du produit, affiché dans le tableau de bord (null dans la fiche).
  final String? productName;

  @override
  Widget build(BuildContext context) {
    final isEntry = movement.isEntry;
    final color = isEntry ? const Color(0xFF2E7D32) : const Color(0xFFE65100);
    final sign = isEntry ? '+' : '−';
    final quantityText = '$sign${movement.quantity} $unitSymbol';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(isEntry ? Icons.south_west : Icons.north_east, color: color, size: 20),
      ),
      title: Text(productName ?? '${movement.type.label} · $quantityText'),
      subtitle: Text(
        movement.note.isEmpty
            ? formatDateTime(movement.date)
            : '${movement.note} · ${formatTimeAgo(movement.date)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: productName == null
          ? null
          : Text(quantityText, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
    );
  }
}

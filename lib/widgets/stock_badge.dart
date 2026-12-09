import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/category_style.dart';

/// Petite pastille colorée : « En stock », « Stock faible » ou « Rupture ».
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.status, this.onImage = false});

  final StockStatus status;

  /// Vrai quand la pastille est posée sur une image : fond opaque.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    final background = onImage
        ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.92)
        : color.withValues(alpha: 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

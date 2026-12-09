import 'package:material_ui/material_ui.dart';

import '../models/product.dart';

/// Icône et couleur de chaque catégorie.
///
/// On utilise une extension pour garder le modèle Product indépendant de
/// Flutter : le modèle connaît le libellé, l'interface choisit l'apparence.
extension CategoryStyle on ProductCategory {
  IconData get icon => switch (this) {
        ProductCategory.alimentation => Icons.restaurant,
        ProductCategory.boissons => Icons.local_drink,
        ProductCategory.hygiene => Icons.soap,
        ProductCategory.entretien => Icons.cleaning_services,
        ProductCategory.papeterie => Icons.edit_note,
      };

  Color get color => switch (this) {
        ProductCategory.alimentation => const Color(0xFFE07A1F),
        ProductCategory.boissons => const Color(0xFF1E88E5),
        ProductCategory.hygiene => const Color(0xFF8E24AA),
        ProductCategory.entretien => const Color(0xFF00897B),
        ProductCategory.papeterie => const Color(0xFF6D4C41),
      };
}

/// Icône et couleur de chaque état de stock.
extension StockStatusStyle on StockStatus {
  IconData get icon => switch (this) {
        StockStatus.ok => Icons.check_circle,
        StockStatus.low => Icons.warning_amber_rounded,
        StockStatus.outOfStock => Icons.error,
      };

  Color get color => switch (this) {
        StockStatus.ok => const Color(0xFF2E7D32),
        StockStatus.low => const Color(0xFFE65100),
        StockStatus.outOfStock => const Color(0xFFC62828),
      };
}

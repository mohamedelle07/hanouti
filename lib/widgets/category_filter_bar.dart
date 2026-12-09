import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/category_style.dart';

/// Barre horizontale de filtres : favoris + catégories.
///
/// Widget sans état : il affiche la sélection reçue du parent et lui renvoie
/// les choix de l'utilisateur par des fonctions de rappel.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selected,
    required this.favoritesOnly,
    required this.onCategorySelected,
    required this.onFavoritesChanged,
  });

  /// Catégorie sélectionnée, ou null pour « Tous ».
  final ProductCategory? selected;
  final bool favoritesOnly;
  final ValueChanged<ProductCategory?> onCategorySelected;
  final ValueChanged<bool> onFavoritesChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          FilterChip(
            avatar: Icon(favoritesOnly ? Icons.favorite : Icons.favorite_border, size: 18, color: Colors.redAccent),
            showCheckmark: false,
            label: const Text('Favoris'),
            selected: favoritesOnly,
            onSelected: onFavoritesChanged,
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Tous'),
            selected: selected == null,
            onSelected: (_) => onCategorySelected(null),
          ),
          for (final category in ProductCategory.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: Icon(category.icon, size: 18, color: category.color),
              showCheckmark: false,
              label: Text(category.label),
              selected: selected == category,
              // Un deuxième appui sur la même catégorie revient à « Tous ».
              onSelected: (_) => onCategorySelected(selected == category ? null : category),
            ),
          ],
        ],
      ),
    );
  }
}

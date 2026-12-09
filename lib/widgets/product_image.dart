import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/category_style.dart';

/// Image locale d'un produit (Image.asset), avec une icône de secours.
///
/// Si [useHero] est vrai, l'image est enveloppée dans un Hero : elle
/// « vole » de la liste vers la fiche produit pendant la navigation.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.size,
    this.borderRadius = 12,
    this.useHero = false,
  });

  final Product product;

  /// Taille du carré ; si null, l'image remplit l'espace disponible.
  final double? size;
  final double borderRadius;
  final bool useHero;

  static String heroTag(String productId) => 'product-image-$productId';

  @override
  Widget build(BuildContext context) {
    Widget image = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        product.imagePath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        // Si l'image est absente, on affiche l'icône de la catégorie.
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: product.category.color.withValues(alpha: 0.15),
          child: Icon(
            product.category.icon,
            color: product.category.color,
            size: (size ?? 64) * 0.5,
          ),
        ),
      ),
    );

    if (useHero) {
      image = Hero(tag: heroTag(product.id), child: image);
    }
    return image;
  }
}

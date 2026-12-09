import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import 'product_image.dart';

/// Actions proposées après un appui long sur un produit.
enum QuickAction { open, addOne, removeOne, favorite, share, delete }

/// Menu d'actions rapides affiché en bas de l'écran.
/// Il renvoie l'action choisie avec Navigator.pop(context, action).
class QuickActionsSheet extends StatelessWidget {
  const QuickActionsSheet({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;

    Widget action(QuickAction value, IconData icon, String label, {Color? color, bool enabled = true}) {
      return ListTile(
        enabled: enabled,
        leading: Icon(icon, color: enabled ? color : null),
        title: Text(label, style: color == error ? TextStyle(color: error) : null),
        onTap: () => Navigator.pop(context, value),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: ProductImage(product: product, size: 44, borderRadius: 10),
              title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Stock : ${product.quantity} ${product.unit.symbol}'),
            ),
            const Divider(height: 1),
            action(QuickAction.open, Icons.open_in_new, 'Ouvrir la fiche'),
            action(QuickAction.addOne, Icons.add_circle_outline, 'Entrée +1', color: const Color(0xFF2E7D32)),
            action(
              QuickAction.removeOne,
              Icons.remove_circle_outline,
              'Sortie −1 (vente)',
              color: const Color(0xFFE65100),
              enabled: product.quantity > 0,
            ),
            action(
              QuickAction.favorite,
              product.isFavorite ? Icons.favorite : Icons.favorite_border,
              product.isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
              color: Colors.redAccent,
            ),
            action(QuickAction.share, Icons.share_outlined, 'Partager la fiche'),
            action(QuickAction.delete, Icons.delete_outline, 'Supprimer', color: error),
          ],
        ),
      ),
    );
  }
}

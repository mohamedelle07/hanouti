import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../models/shop_info.dart';
import '../../models/stock_movement.dart';
import '../../utils/formatters.dart';
import '../../widgets/category_bar_chart.dart';
import '../../widgets/movement_tile.dart';
import '../../widgets/stat_card.dart';

/// Onglet « Tableau de bord ».
///
/// StatelessWidget : il ne garde aucun état. Il reçoit toutes ses données
/// par le constructeur et se redessine quand l'écran principal change.
class DashboardTab extends StatelessWidget {
  const DashboardTab({
    super.key,
    required this.shop,
    required this.products,
    required this.restockList,
    required this.totalValue,
    required this.valueByCategory,
    required this.recentMovements,
    required this.findProduct,
    required this.onOpenRestock,
  });

  final ShopInfo shop;
  final List<Product> products;
  final List<Product> restockList;
  final double totalValue;
  final Map<ProductCategory, double> valueByCategory;
  final List<StockMovement> recentMovements;
  final Product? Function(String id) findProduct;
  final VoidCallback onOpenRestock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lowCount = products.where((p) => p.status == StockStatus.low).length;
    final outCount = products.where((p) => p.isOutOfStock).length;
    const orange = Color(0xFFE65100);
    const red = Color(0xFFC62828);
    const green = Color(0xFF2E7D32);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Bonjour ${shop.firstName} !',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          "Voici l'état de votre stock au ${formatDate(DateTime.now())}.",
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) => GridView.count(
            crossAxisCount: constraints.maxWidth >= 600 ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              StatCard(
                title: 'Produits référencés',
                value: '${products.length}',
                icon: Icons.inventory_2,
                color: theme.colorScheme.primary,
              ),
              StatCard(
                title: 'Valeur du stock',
                value: formatCompactPrice(totalValue),
                icon: Icons.account_balance_wallet,
                color: const Color(0xFF3949AB),
              ),
              StatCard(
                title: 'Stock faible',
                value: '$lowCount',
                icon: Icons.warning_amber_rounded,
                color: orange,
                onTap: onOpenRestock,
              ),
              StatCard(
                title: 'Ruptures',
                value: '$outCount',
                icon: Icons.remove_shopping_cart,
                color: red,
                onTap: onOpenRestock,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: (restockList.isEmpty ? green : orange).withValues(alpha: 0.08),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Icon(
              restockList.isEmpty ? Icons.verified : Icons.shopping_cart_checkout,
              color: restockList.isEmpty ? green : orange,
              size: 32,
            ),
            title: Text(
              restockList.isEmpty
                  ? 'Aucun produit à commander'
                  : '${restockList.length} produit(s) à commander',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              restockList.isEmpty
                  ? 'Tous les produits sont au-dessus de leur seuil.'
                  : restockList.take(3).map((p) => p.name).join(', ') + (restockList.length > 3 ? '…' : ''),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenRestock,
          ),
        ),
        const SizedBox(height: 20),
        Text('Valeur du stock par catégorie', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CategoryBarChart(values: valueByCategory),
          ),
        ),
        const SizedBox(height: 20),
        Text('Derniers mouvements', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: recentMovements.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aucun mouvement enregistré pour le moment.'),
                )
              : Column(
                  children: [
                    for (final movement in recentMovements)
                      MovementTile(
                        movement: movement,
                        productName: findProduct(movement.productId)?.name ?? 'Produit supprimé',
                        unitSymbol: findProduct(movement.productId)?.unit.symbol ?? '',
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

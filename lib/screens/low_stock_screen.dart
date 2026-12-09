import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../models/shop_info.dart';
import '../models/supplier.dart';
import '../services/contact_service.dart';
import '../utils/feedback.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';

/// Préparation de la commande : produits en stock faible ou en rupture.
///
/// L'utilisateur coche les produits (Checkbox), ajuste les quantités,
/// puis partage le bon de commande, regroupé par fournisseur.
class LowStockScreen extends StatefulWidget {
  const LowStockScreen({
    super.key,
    required this.products,
    required this.suppliers,
    required this.shop,
  });

  final List<Product> products;
  final List<Supplier> suppliers;
  final ShopInfo shop;

  @override
  State<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends State<LowStockScreen> {
  late final Set<String> _selected = {for (final p in widget.products) p.id};
  late final Map<String, int> _quantities = {
    for (final p in widget.products) p.id: p.suggestedOrder,
  };

  bool get _allSelected => _selected.length == widget.products.length;

  double get _estimatedCost => widget.products
      .where((p) => _selected.contains(p.id))
      .fold<double>(0, (sum, p) => sum + p.purchasePrice * _quantities[p.id]!);

  String _supplierName(String id) =>
      widget.suppliers.firstWhere((s) => s.id == id, orElse: () => widget.suppliers.first).name;

  void _changeQuantity(String productId, int delta) {
    final next = _quantities[productId]! + delta;
    if (next < 1) return;
    setState(() => _quantities[productId] = next);
  }

  String _buildOrderText() {
    final buffer = StringBuffer()
      ..writeln('Bon de commande - ${widget.shop.shopName}')
      ..writeln('Date : ${formatDate(DateTime.now())}');
    for (final supplier in widget.suppliers) {
      final items = widget.products
          .where((p) => p.supplierId == supplier.id && _selected.contains(p.id))
          .toList();
      if (items.isEmpty) continue;
      buffer
        ..writeln()
        ..writeln('${supplier.name} (${supplier.phone})');
      for (final p in items) {
        buffer.writeln('- ${p.name} : ${_quantities[p.id]} ${p.unit.symbol}');
      }
    }
    buffer
      ..writeln()
      ..writeln('Coût estimé : ${formatPrice(_estimatedCost)}')
      ..write('Merci, ${widget.shop.managerName}');
    return buffer.toString();
  }

  Future<void> _shareOrder() async {
    if (_selected.isEmpty) {
      showAppSnackBar(context, 'Cochez au moins un produit', icon: Icons.info_outline);
      return;
    }
    await launchWithFeedback(
      context,
      ContactService.shareText(_buildOrderText(), subject: 'Bon de commande'),
      error: 'Le partage est indisponible sur cet appareil',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final products = widget.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Réapprovisionnement')),
      body: products.isEmpty
          ? const EmptyState(
              title: 'Tout est en stock',
              message: "Aucun produit n'a atteint son seuil d'alerte.",
            )
          : Column(
              children: [
                CheckboxListTile(
                  value: _allSelected,
                  onChanged: (value) => setState(() {
                    if (value == true) {
                      _selected.addAll(products.map((p) => p.id));
                    } else {
                      _selected.clear();
                    }
                  }),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Tout sélectionner', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${_selected.length} / ${products.length} produits cochés'),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final quantity = _quantities[product.id]!;
                      return CheckboxListTile(
                        value: _selected.contains(product.id),
                        onChanged: (value) => setState(() {
                          if (value == true) {
                            _selected.add(product.id);
                          } else {
                            _selected.remove(product.id);
                          }
                        }),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          'Stock ${product.quantity} / seuil ${product.minQuantity} · ${_supplierName(product.supplierId)}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        secondary: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Moins',
                              visualDensity: VisualDensity.compact,
                              onPressed: quantity > 1 ? () => _changeQuantity(product.id, -1) : null,
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('$quantity', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                            IconButton(
                              tooltip: 'Plus',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _changeQuantity(product.id, 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: products.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Coût estimé : ${formatPrice(_estimatedCost)}',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _shareOrder,
                        icon: const Icon(Icons.send),
                        label: Text('Envoyer la commande (${_selected.length})'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../models/product.dart';
import '../../models/stock_movement.dart';
import '../../services/contact_service.dart';
import '../../services/stock_repository.dart';
import '../../utils/feedback.dart';
import '../../widgets/category_filter_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_grid_card.dart';
import '../../widgets/product_list_tile.dart';
import '../../widgets/quick_actions_sheet.dart';
import '../product_detail_screen.dart';

/// Onglet « Produits » : recherche, filtres, liste ou grille, et gestes.
///
/// Gestes disponibles :
/// - appui : ouvrir la fiche ; double appui : favori ; appui long : menu ;
/// - (liste) balayage vers la droite : +1 ; vers la gauche : supprimer.
class ProductsTab extends StatefulWidget {
  const ProductsTab({
    super.key,
    required this.gridView,
    required this.onDataChanged,
    required this.onAddProduct,
  });

  final bool gridView;

  /// Prévient l'écran principal que les données ont changé.
  final VoidCallback onDataChanged;
  final VoidCallback onAddProduct;

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  final _repo = StockRepository.instance;
  final _searchController = TextEditingController();
  String _query = '';
  ProductCategory? _category;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> get _visibleProducts {
    final query = _query.trim().toLowerCase();
    return _repo.products.where((product) {
      final matchesQuery = query.isEmpty || product.name.toLowerCase().contains(query);
      final matchesCategory = _category == null || product.category == _category;
      final matchesFavorite = !_favoritesOnly || product.isFavorite;
      return matchesQuery && matchesCategory && matchesFavorite;
    }).toList();
  }

  void _notifyChange() {
    if (mounted) widget.onDataChanged();
  }

  // --- Navigation -----------------------------------------------------------

  Future<void> _openDetail(Product product) async {
    // Données A -> B : le produit est passé au constructeur de la fiche.
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)),
    );
    _notifyChange(); // la fiche a pu modifier le produit
  }

  // --- Actions déclenchées par les gestes ------------------------------------

  void _toggleFavorite(Product product) {
    final updated = _repo.toggleFavorite(product.id);
    HapticFeedback.selectionClick();
    _notifyChange();
    showAppSnackBar(
      context,
      updated.isFavorite ? '« ${product.name} » ajouté aux favoris' : '« ${product.name} » retiré des favoris',
      icon: updated.isFavorite ? Icons.favorite : Icons.favorite_border,
    );
  }

  void _quickMove(Product product, MovementType type) {
    final updated = _repo.applyMovement(StockMovement(
      id: _repo.nextId('m'),
      productId: product.id,
      type: type,
      quantity: 1,
      date: DateTime.now(),
      note: type == MovementType.entree ? 'Entrée rapide' : 'Vente rapide',
    ));
    HapticFeedback.lightImpact();
    _notifyChange();
    final sign = type == MovementType.entree ? '+1' : '−1';
    showAppSnackBar(
      context,
      '$sign ${product.unit.symbol} · ${product.name} (stock : ${updated.quantity})',
      icon: type == MovementType.entree ? Icons.add_circle : Icons.remove_circle,
    );
  }

  Future<bool> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce produit ?'),
        content: Text('« ${product.name} » sera retiré du stock.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _delete(Product product) {
    final index = _repo.removeProduct(product.id);
    _notifyChange();
    showAppSnackBar(
      context,
      '« ${product.name} » supprimé',
      icon: Icons.delete_outline,
      action: SnackBarAction(
        label: 'Annuler',
        onPressed: () {
          _repo.restoreProduct(product, index);
          _notifyChange();
        },
      ),
    );
  }

  Future<void> _showQuickActions(Product product) async {
    HapticFeedback.mediumImpact(); // vibration : l'appui long est reconnu
    final action = await showModalBottomSheet<QuickAction>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => QuickActionsSheet(product: product),
    );
    if (action == null || !mounted) return;

    switch (action) {
      case QuickAction.open:
        await _openDetail(product);
      case QuickAction.addOne:
        _quickMove(product, MovementType.entree);
      case QuickAction.removeOne:
        _quickMove(product, MovementType.sortie);
      case QuickAction.favorite:
        _toggleFavorite(product);
      case QuickAction.share:
        await launchWithFeedback(
          context,
          ContactService.shareText(_repo.productSheet(product), subject: product.name),
        );
      case QuickAction.delete:
        if (await _confirmDelete(product) && mounted) {
          _delete(product);
        }
    }
  }

  // --- Interface -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final products = _visibleProducts;
    final hasFilters = _query.isNotEmpty || _category != null || _favoritesOnly;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Rechercher un produit',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Effacer',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
        ),
        CategoryFilterBar(
          selected: _category,
          favoritesOnly: _favoritesOnly,
          onCategorySelected: (category) => setState(() => _category = category),
          onFavoritesChanged: (value) => setState(() => _favoritesOnly = value),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                products.length <= 1 ? '${products.length} produit' : '${products.length} produits',
                style: theme.textTheme.labelLarge,
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  widget.gridView ? 'Appui long : actions' : '→ +1   ← supprimer',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? (hasFilters
                  ? const EmptyState(
                      title: 'Aucun résultat',
                      message: 'Essayez un autre mot ou une autre catégorie.',
                    )
                  : EmptyState(
                      title: 'Votre stock est vide',
                      message: 'Ajoutez votre premier produit pour commencer.',
                      actionLabel: 'Ajouter un produit',
                      onAction: widget.onAddProduct,
                    ))
              : widget.gridView
                  ? _buildGrid(products)
                  : _buildList(products),
        ),
      ],
    );
  }

  Widget _buildList(List<Product> products) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), // place pour le bouton +
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Dismissible(
            key: ValueKey(product.id),
            background: const _SwipeBackground(
              color: Color(0xFF2E7D32),
              icon: Icons.add_circle,
              label: 'Entrée +1',
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: const _SwipeBackground(
              color: Color(0xFFC62828),
              icon: Icons.delete,
              label: 'Supprimer',
              alignment: Alignment.centerRight,
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                _quickMove(product, MovementType.entree);
                return false; // la ligne revient à sa place
              }
              return _confirmDelete(product);
            },
            onDismissed: (_) => _delete(product),
            child: ProductListTile(
              product: product,
              onTap: () => _openDetail(product),
              onDoubleTap: () => _toggleFavorite(product),
              onLongPress: () => _showQuickActions(product),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<Product> products) {
    // LayoutBuilder : 2 colonnes sur téléphone, 3 ou 4 sur tablette.
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 600
                ? 3
                : 2;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductGridCard(
              product: product,
              onTap: () => _openDetail(product),
              onDoubleTap: () => _toggleFavorite(product),
              onLongPress: () => _showQuickActions(product),
            );
          },
        );
      },
    );
  }
}

/// Fond coloré visible pendant le balayage d'une ligne.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final String label;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

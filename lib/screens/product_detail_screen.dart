import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../models/stock_movement.dart';
import '../models/supplier.dart';
import '../services/contact_service.dart';
import '../services/stock_repository.dart';
import '../utils/category_style.dart';
import '../utils/feedback.dart';
import '../utils/formatters.dart';
import '../widgets/movement_sheet.dart';
import '../widgets/movement_tile.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/stock_badge.dart';
import 'home_screen.dart';
import 'product_form_screen.dart';
import 'supplier_detail_screen.dart';

/// Fiche détaillée d'un produit.
///
/// Le produit arrive par le constructeur (passage de données A -> B).
/// L'écran garde sa propre copie (_product) et la met à jour avec setState()
/// après chaque modification enregistrée dans le dépôt.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _repo = StockRepository.instance;
  late Product _product;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  Supplier get _supplier => _repo.supplierById(_product.supplierId);

  // --- Gestes et actions -----------------------------------------------------

  /// Double appui sur l'image : favori + cœur animé au centre.
  void _toggleFavorite() {
    final updated = _repo.toggleFavorite(_product.id);
    HapticFeedback.lightImpact();
    setState(() {
      _product = updated;
      _showHeart = true;
    });
    Future.delayed(const Duration(milliseconds: 750), () {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  void _setQuantity(int quantity, String note) {
    if (quantity < 0 || quantity == _product.quantity) return;
    setState(() => _product = _repo.setQuantity(_product.id, quantity, note: note));
  }

  Future<void> _askExactQuantity() async {
    final value = await showDialog<int>(
      context: context,
      builder: (context) => ExactQuantityDialog(
        initialValue: _product.quantity,
        unit: _product.unit.symbol,
      ),
    );
    if (value == null || !mounted) return;
    _setQuantity(value, 'Inventaire (quantité comptée)');
    showAppSnackBar(context, 'Quantité fixée à $value ${_product.unit.symbol}', icon: Icons.fact_check);
  }

  Future<void> _addMovement(MovementType type) async {
    final movement = await showModalBottomSheet<StockMovement>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => MovementSheet(product: _product, initialType: type),
    );
    if (movement == null || !mounted) return;
    setState(() => _product = _repo.applyMovement(movement));
    showAppSnackBar(
      context,
      '${movement.type.label} de ${movement.quantity} ${_product.unit.symbol} enregistrée',
      icon: Icons.check_circle,
    );
  }

  Future<void> _edit() async {
    final edited = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormScreen(product: _product, suppliers: _repo.suppliers),
      ),
    );
    if (edited == null || !mounted) return;
    _repo.updateProduct(edited);
    setState(() => _product = edited);
    showAppSnackBar(context, 'Produit mis à jour', icon: Icons.check_circle);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce produit ?'),
        content: Text('« ${_product.name} » et sa fiche seront retirés du stock.'),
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
    if (confirmed != true || !mounted) return;

    _repo.removeProduct(_product.id);
    final messenger = ScaffoldMessenger.of(context);
    // Retour direct à l'écran principal, quel que soit le chemin parcouru.
    Navigator.popUntil(context, ModalRoute.withName(HomeScreen.routeName));
    messenger.showSnackBar(SnackBar(content: Text('« ${_product.name} » supprimé')));
  }

  String _orderMessage(Supplier supplier) =>
      'Bonjour ${supplier.contactName}, je souhaite commander '
      '${_product.suggestedOrder} ${_product.unit.symbol} de « ${_product.name} ». '
      'Merci de me confirmer la livraison.';

  Future<void> _openSupplier() async {
    final supplier = _supplier;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SupplierDetailScreen(
          supplier: supplier,
          products: _repo.productsOf(supplier.id),
        ),
      ),
    );
  }

  // --- Interface -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final supplier = _supplier;
    final movements = _repo.movementsOf(_product.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(_product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Partager',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => launchWithFeedback(
              context,
              ContactService.shareText(_repo.productSheet(_product), subject: _product.name),
            ),
          ),
          IconButton(tooltip: 'Modifier', icon: const Icon(Icons.edit_outlined), onPressed: _edit),
          IconButton(tooltip: 'Supprimer', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _buildHeader(theme),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStockCard(theme),
                const SizedBox(height: 12),
                _buildPriceCard(theme),
                const SizedBox(height: 12),
                _buildSupplierCard(theme, supplier),
                const SizedBox(height: 20),
                Text('Historique des mouvements', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Card(
                  child: movements.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Aucun mouvement pour ce produit.'),
                        )
                      : Column(
                          children: [
                            for (final movement in movements)
                              MovementTile(movement: movement, unitSymbol: _product.unit.symbol),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// En-tête : image (Hero) + dégradé + textes + pastilles, superposés (Stack).
  Widget _buildHeader(ThemeData theme) {
    return GestureDetector(
      onDoubleTap: _toggleFavorite,
      child: SizedBox(
        height: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ProductImage(product: _product, borderRadius: 0, useHero: true),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(_product.category.icon, size: 16, color: Colors.white70),
                            const SizedBox(width: 6),
                            Text(_product.category.label, style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StockBadge(status: _product.status, onImage: true),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IconButton.filledTonal(
                tooltip: _product.isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
                onPressed: _toggleFavorite,
                icon: Icon(
                  _product.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.redAccent,
                ),
              ),
            ),
            Positioned(
              top: 18,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Double appui = favori',
                  style: TextStyle(color: Colors.white, fontSize: 11.5),
                ),
              ),
            ),
            // Cœur qui apparaît puis disparaît après un double appui.
            Center(
              child: AnimatedScale(
                scale: _showHeart ? 1 : 0.3,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutBack,
                child: AnimatedOpacity(
                  opacity: _showHeart ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    _product.isFavorite ? Icons.favorite : Icons.heart_broken,
                    size: 96,
                    color: Colors.white,
                    shadows: const [Shadow(blurRadius: 16, color: Colors.black45)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Quantité en stock', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              'Balayez le chiffre vers le haut ou le bas · double appui pour saisir',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            QuantityStepper(
              value: _product.quantity,
              unit: _product.unit.symbol,
              onChanged: (value) => _setQuantity(value, 'Ajustement rapide'),
              onExactValueRequested: _askExactQuantity,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _addMovement(MovementType.entree),
                    icon: const Icon(Icons.south_west),
                    label: const Text('Entrée'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _product.quantity == 0 ? null : () => _addMovement(MovementType.sortie),
                    icon: const Icon(Icons.north_east),
                    label: const Text('Sortie'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceCard(ThemeData theme) {
    Widget row(String label, String value, {Color? color}) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const Spacer(),
            Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      );
    }

    final marginColor = _product.margin < 0 ? theme.colorScheme.error : const Color(0xFF2E7D32);

    return Card(
      child: Column(
        children: [
          row("Prix d'achat", formatPrice(_product.purchasePrice)),
          const Divider(height: 1),
          row('Prix de vente', formatPrice(_product.salePrice)),
          const Divider(height: 1),
          row(
            'Marge unitaire',
            '${formatPrice(_product.margin)} (${_product.marginRate.toStringAsFixed(0)} %)',
            color: marginColor,
          ),
          const Divider(height: 1),
          row('Valeur du stock', formatPrice(_product.stockValue)),
          const Divider(height: 1),
          row(
            "Seuil d'alerte",
            _product.alertEnabled ? '${_product.minQuantity} ${_product.unit.symbol}' : 'Désactivé',
          ),
          const Divider(height: 1),
          row('Dernière mise à jour', formatDateTime(_product.updatedAt)),
        ],
      ),
    );
  }

  Widget _buildSupplierCard(ThemeData theme, Supplier supplier) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openSupplier,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(supplier.initials, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fournisseur', style: theme.textTheme.labelSmall),
                    Text(supplier.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text('${supplier.contactName} · ${supplier.city}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Appeler',
                icon: const Icon(Icons.call),
                onPressed: () => launchWithFeedback(context, ContactService.callPhone(supplier.phone)),
              ),
              IconButton(
                tooltip: 'Commander par SMS',
                icon: const Icon(Icons.sms_outlined),
                onPressed: () => launchWithFeedback(
                  context,
                  ContactService.sendSms(supplier.phone, _orderMessage(supplier)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../models/shop_info.dart';
import '../models/supplier.dart';
import '../services/contact_service.dart';
import '../services/stock_repository.dart';
import '../utils/feedback.dart';
import 'low_stock_screen.dart';
import 'product_form_screen.dart';
import 'supplier_detail_screen.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/products_tab.dart';
import 'tabs/suppliers_tab.dart';
import 'welcome_screen.dart';

/// Écran principal avec trois onglets : Produits, Tableau de bord, Fournisseurs.
///
/// Il possède l'état partagé (onglet actuel, mode liste/grille). Quand un
/// onglet modifie les données, il appelle `onDataChanged` et cet écran se
/// redessine avec `setState()` : tous les onglets voient la nouvelle version.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = StockRepository.instance;
  int _tabIndex = 0;
  bool _gridView = false;

  /// Récupère l'argument de la route nommée (envoyé par WelcomeScreen).
  ShopInfo get _shop =>
      ModalRoute.of(context)?.settings.arguments as ShopInfo? ?? ShopInfo.demo();

  void _refresh() => setState(() {});

  Future<void> _addProduct() async {
    // Données B -> A : le formulaire renvoie le produit avec Navigator.pop.
    final created = await Navigator.push<Product>(
      context,
      MaterialPageRoute(builder: (context) => ProductFormScreen(suppliers: _repo.suppliers)),
    );
    if (created == null || !mounted) return;
    setState(() => _repo.addProduct(created));
    showAppSnackBar(context, '« ${created.name} » ajouté au stock', icon: Icons.check_circle);
  }

  Future<void> _openLowStock() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LowStockScreen(
          products: _repo.restockList,
          suppliers: _repo.suppliers,
          shop: _shop,
        ),
      ),
    );
    _refresh();
  }

  Future<void> _openSupplier(Supplier supplier) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SupplierDetailScreen(
          supplier: supplier,
          products: _repo.productsOf(supplier.id),
        ),
      ),
    );
    _refresh();
  }

  Future<void> _shareReport() async {
    final shop = _shop;
    await launchWithFeedback(
      context,
      ContactService.shareText(_repo.stockReport(shop), subject: 'Rapport de stock - ${shop.shopName}'),
      error: 'Le partage est indisponible sur cet appareil',
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.logout),
        title: const Text('Se déconnecter ?'),
        content: const Text(
          "Vous reviendrez à l'écran d'accueil. Les données de cette session ne sont pas sauvegardées.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Se déconnecter')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Vide toute la pile de navigation : impossible de revenir en arrière.
    Navigator.pushNamedAndRemoveUntil(context, WelcomeScreen.routeName, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shop = _shop;
    final restockCount = _repo.restockList.length;
    const tabTitles = ['Produits', 'Tableau de bord', 'Fournisseurs'];

    Widget alertBadge(Widget icon) => Badge(
          isLabelVisible: shop.alertsEnabled && restockCount > 0,
          label: Text('$restockCount'),
          child: icon,
        );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(shop.shopName, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${shop.shopType.label} · ${tabTitles[_tabIndex]}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          if (_tabIndex == 0)
            IconButton(
              tooltip: _gridView ? 'Afficher en liste' : 'Afficher en grille',
              icon: Icon(_gridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
              onPressed: () => setState(() => _gridView = !_gridView),
            ),
          PopupMenuButton<String>(
            tooltip: 'Menu',
            onSelected: (value) {
              if (value == 'share') _shareReport();
              if (value == 'logout') _logout();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'share',
                child: ListTile(leading: Icon(Icons.ios_share), title: Text('Partager le rapport')),
              ),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(leading: Icon(Icons.logout), title: Text('Se déconnecter')),
              ),
            ],
          ),
        ],
      ),
      // IndexedStack garde chaque onglet en mémoire (recherche, défilement).
      body: IndexedStack(
        index: _tabIndex,
        children: [
          ProductsTab(
            gridView: _gridView,
            onDataChanged: _refresh,
            onAddProduct: _addProduct,
          ),
          DashboardTab(
            shop: shop,
            products: _repo.products,
            restockList: _repo.restockList,
            totalValue: _repo.totalStockValue,
            valueByCategory: _repo.valueByCategory(),
            recentMovements: _repo.recentMovements(),
            findProduct: _repo.productById,
            onOpenRestock: _openLowStock,
          ),
          SuppliersTab(
            suppliers: _repo.suppliers,
            productCountOf: (supplier) => _repo.productsOf(supplier.id).length,
            onOpen: _openSupplier,
          ),
        ],
      ),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _addProduct,
              icon: const Icon(Icons.add),
              label: const Text('Produit'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Produits',
          ),
          NavigationDestination(
            icon: alertBadge(const Icon(Icons.space_dashboard_outlined)),
            selectedIcon: alertBadge(const Icon(Icons.space_dashboard)),
            label: 'Tableau de bord',
          ),
          const NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping),
            label: 'Fournisseurs',
          ),
        ],
      ),
    );
  }
}

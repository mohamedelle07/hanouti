import '../models/product.dart';
import '../models/stock_movement.dart';
import '../models/supplier.dart';

/// Données de démonstration chargées au démarrage.
///
/// Les fournisseurs, numéros de téléphone et adresses e-mail sont fictifs
/// (domaine example.com). Remplacez-les par vos propres numéros pour tester
/// les appels et les SMS sur un vrai téléphone.
class SampleData {
  SampleData._();

  static const String _img = 'assets/images/products';

  /// Toutes les images proposées dans le formulaire produit.
  static const List<String> productImages = [
    '$_img/huile_olive.png',
    '$_img/couscous.png',
    '$_img/harissa.png',
    '$_img/tomate.png',
    '$_img/thon.png',
    '$_img/pates.png',
    '$_img/cafe.png',
    '$_img/the.png',
    '$_img/biscuits.png',
    '$_img/eau.png',
    '$_img/lait.png',
    '$_img/jus.png',
    '$_img/savon.png',
    '$_img/dentifrice.png',
    '$_img/eponge.png',
    '$_img/javel.png',
    '$_img/cahier.png',
    '$_img/stylo.png',
    '$_img/generic_alimentation.png',
    '$_img/generic_boissons.png',
    '$_img/generic_hygiene.png',
    '$_img/generic_entretien.png',
    '$_img/generic_papeterie.png',
  ];

  /// Image par défaut d'une catégorie (ex. generic_boissons.png).
  static String genericImageFor(ProductCategory category) =>
      '$_img/generic_${category.name}.png';

  static List<Supplier> suppliers() => const [
        Supplier(
          id: 's1',
          name: 'Grossiste El Amen',
          contactName: 'Slim Ghorbel',
          phone: '+216 74 000 101',
          email: 'commandes.elamen@example.com',
          address: 'Route de Tunis, km 4',
          city: 'Sfax',
          latitude: 34.7406,
          longitude: 10.7603,
        ),
        Supplier(
          id: 's2',
          name: 'Distribution Nour Boissons',
          contactName: 'Mouna Jaziri',
          phone: '+216 71 000 202',
          email: 'nour.boissons@example.com',
          address: 'Zone industrielle Charguia',
          city: 'Tunis',
          latitude: 36.8380,
          longitude: 10.2070,
        ),
        Supplier(
          id: 's3',
          name: 'Hygiène Plus SARL',
          contactName: 'Karim Ben Salem',
          phone: '+216 73 000 303',
          email: 'contact.hygieneplus@example.com',
          address: 'Avenue Léopold Sédar Senghor',
          city: 'Sousse',
          latitude: 35.8256,
          longitude: 10.6360,
        ),
        Supplier(
          id: 's4',
          name: 'Papeterie El Manar',
          contactName: 'Amel Trabelsi',
          phone: '+216 71 000 404',
          email: 'papeterie.elmanar@example.com',
          address: 'Rue de Marseille',
          city: 'Tunis',
          latitude: 36.8003,
          longitude: 10.1806,
        ),
        Supplier(
          id: 's5',
          name: 'Moulin El Baraka',
          contactName: 'Ali Frikha',
          phone: '+216 74 000 505',
          email: 'moulin.elbaraka@example.com',
          address: 'Route de Gremda, km 7',
          city: 'Sfax',
          latitude: 34.7950,
          longitude: 10.7300,
        ),
      ];

  static List<Product> products() {
    final now = DateTime.now();
    Product item(
      String id,
      String name,
      ProductCategory category,
      ProductUnit unit,
      double buy,
      double sell,
      int quantity,
      int min,
      String supplierId,
      String image, {
      bool favorite = false,
      int hoursAgo = 24,
    }) {
      return Product(
        id: id,
        name: name,
        category: category,
        unit: unit,
        purchasePrice: buy,
        salePrice: sell,
        quantity: quantity,
        minQuantity: min,
        supplierId: supplierId,
        imagePath: '$_img/$image',
        updatedAt: now.subtract(Duration(hours: hoursAgo)),
        isFavorite: favorite,
      );
    }

    const food = ProductCategory.alimentation;
    const drinks = ProductCategory.boissons;
    const hygiene = ProductCategory.hygiene;
    const cleaning = ProductCategory.entretien;
    const paper = ProductCategory.papeterie;
    const pcs = ProductUnit.piece;

    return [
      item('p01', "Huile d'olive vierge (vrac)", food, ProductUnit.litre, 14.0, 16.5, 35, 10, 's5', 'huile_olive.png', favorite: true, hoursAgo: 48),
      item('p02', 'Couscous moyen (vrac)', food, ProductUnit.kg, 1.6, 1.95, 42, 15, 's1', 'couscous.png'),
      item('p03', 'Harissa 380 g', food, pcs, 2.2, 2.8, 18, 8, 's1', 'harissa.png', favorite: true, hoursAgo: 3),
      item('p04', 'Tomate concentrée 400 g', food, pcs, 2.4, 2.95, 26, 10, 's1', 'tomate.png'),
      item('p05', "Thon à l'huile 160 g", food, pcs, 4.1, 4.9, 4, 10, 's1', 'thon.png', hoursAgo: 20),
      item('p06', 'Spaghetti 500 g', food, pcs, 1.15, 1.4, 60, 20, 's1', 'pates.png'),
      item('p07', 'Café moulu 250 g', food, pcs, 6.5, 7.8, 3, 6, 's1', 'cafe.png', hoursAgo: 2),
      item('p08', 'Thé vert 100 g', food, pcs, 2.3, 2.9, 15, 6, 's1', 'the.png'),
      item('p09', 'Biscuits au chocolat', food, pcs, 0.75, 1.0, 48, 24, 's1', 'biscuits.png'),
      item('p10', 'Eau minérale 1,5 L', drinks, pcs, 0.62, 0.8, 72, 24, 's2', 'eau.png', hoursAgo: 72),
      item('p11', 'Lait demi-écrémé 1 L', drinks, pcs, 1.25, 1.4, 0, 12, 's2', 'lait.png', hoursAgo: 22),
      item('p12', "Jus d'orange 1 L", drinks, pcs, 3.2, 3.9, 9, 6, 's2', 'jus.png'),
      item('p13', 'Savon de toilette', hygiene, pcs, 1.1, 1.5, 22, 8, 's3', 'savon.png'),
      item('p14', 'Dentifrice 75 ml', hygiene, pcs, 2.6, 3.3, 5, 6, 's3', 'dentifrice.png'),
      item('p15', 'Éponges vaisselle (lot de 3)', cleaning, pcs, 0.9, 1.3, 30, 10, 's3', 'eponge.png'),
      item('p16', 'Eau de Javel 1 L', cleaning, pcs, 1.0, 1.3, 2, 6, 's3', 'javel.png'),
      item('p17', 'Cahier 96 pages', paper, pcs, 1.2, 1.6, 8, 20, 's4', 'cahier.png', hoursAgo: 46),
      item('p18', 'Stylo à bille bleu', paper, pcs, 0.35, 0.5, 120, 30, 's4', 'stylo.png', favorite: true, hoursAgo: 120),
    ];
  }

  static List<StockMovement> movements() {
    final now = DateTime.now();
    StockMovement move(String id, String productId, MovementType type, int quantity, int hoursAgo, String note) {
      return StockMovement(
        id: id,
        productId: productId,
        type: type,
        quantity: quantity,
        date: now.subtract(Duration(hours: hoursAgo)),
        note: note,
      );
    }

    const entree = MovementType.entree;
    const sortie = MovementType.sortie;

    return [
      move('m01', 'p07', sortie, 2, 2, 'Ventes du matin'),
      move('m02', 'p03', sortie, 4, 3, 'Ventes'),
      move('m03', 'p05', sortie, 6, 20, 'Ventes'),
      move('m04', 'p11', sortie, 12, 22, 'Ventes de la journée'),
      move('m05', 'p17', sortie, 22, 46, 'Rentrée scolaire'),
      move('m06', 'p01', entree, 20, 48, 'Livraison Moulin El Baraka'),
      move('m07', 'p10', entree, 48, 72, 'Livraison n° 1042'),
      move('m08', 'p18', entree, 100, 120, 'Commande rentrée'),
    ];
  }
}

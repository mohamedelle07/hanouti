import 'package:flutter_test/flutter_test.dart';

import 'package:hanouti/main.dart';
import 'package:hanouti/models/product.dart';
import 'package:hanouti/utils/formatters.dart';

Product _product({int quantity = 10, int min = 5, bool alert = true}) => Product(
      id: 't1',
      name: 'Test',
      category: ProductCategory.alimentation,
      unit: ProductUnit.piece,
      purchasePrice: 2.0,
      salePrice: 2.5,
      quantity: quantity,
      minQuantity: min,
      supplierId: 's1',
      imagePath: 'assets/images/products/generic_alimentation.png',
      updatedAt: DateTime(2026, 12, 1),
      alertEnabled: alert,
    );

void main() {
  group('Modèle Product', () {
    test('calcule la valeur du stock et la marge', () {
      final p = _product(quantity: 10);
      expect(p.stockValue, 20.0);
      expect(p.margin, closeTo(0.5, 0.0001));
      expect(p.marginRate, closeTo(25, 0.0001));
    });

    test("donne l'état du stock selon le seuil", () {
      expect(_product(quantity: 10, min: 5).status, StockStatus.ok);
      expect(_product(quantity: 5, min: 5).status, StockStatus.low);
      expect(_product(quantity: 0, min: 5).status, StockStatus.outOfStock);
      expect(_product(quantity: 2, min: 5, alert: false).status, StockStatus.ok);
    });
  });

  group('Formatage', () {
    test('affiche les prix en dinars avec millimes', () {
      expect(formatPrice(16.5), '16,500 DT');
      expect(formatPrice(4532.75), '4 532,750 DT');
      expect(formatPrice(-0.5), '-0,500 DT');
    });
  });

  testWidgets("l'écran d'accueil refuse un formulaire vide", (tester) async {
    await tester.pumpWidget(const HanoutiApp());
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue !'), findsOneWidget);

    final startButton = find.text('Commencer');
    await tester.ensureVisible(startButton);
    await tester.tap(startButton);
    await tester.pump();

    expect(find.text('Entrez au moins 2 caractères'), findsNWidgets(2));
  });
}

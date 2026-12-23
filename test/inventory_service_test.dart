import 'package:flutter_test/flutter_test.dart';
import 'package:stockmate/model/product.dart';
import 'package:stockmate/service/inventory_service.dart';


void main() {

  late InventoryService inventory;

  setUp(() {
    inventory = InventoryService();
    
  });

  Product sampleProduct({
    String name = 'Coffee',
    int quantity = 10,
    int minimumStock = 5,
  }) {
    return Product(
      id: 0, // The service generates the actual ID.
      name: name,
      category: 'Drinks',
      price: 2.50,
      quantity: quantity,
      minimumStock: minimumStock,
    );
  }

  group('Product operations', () {
    test('adds a product and generates its ID', () {
      final result = inventory.addProduct(sampleProduct());

      expect(result, isTrue);
      expect(inventory.getProducts().length, 1);
      expect(inventory.getProducts().first.id, 1);
      expect(inventory.getProducts().first.name, 'Coffee');
    });

    test('rejects a product with an empty name', () {
      final result = inventory.addProduct(sampleProduct(name: '  '));

      expect(result, isFalse);
      expect(inventory.getProducts(), isEmpty);
    });

    test('updates an existing product', () {
      inventory.addProduct(sampleProduct());

      final product = inventory.getProducts().first;
      final updated = Product(
        id: product.id,
        name: 'Tea',
        category: 'Drinks',
        price: 1.50,
        quantity: 20,
        minimumStock: 4,
      );

      expect(inventory.updateProduct(updated), isTrue);
      expect(inventory.getProducts().first.name, 'Tea');
      expect(inventory.getProducts().first.quantity, 20);
    });

    test('deletes an existing product', () {
      inventory.addProduct(sampleProduct());
      final id = inventory.getProducts().first.id;

      expect(inventory.deleteProduct(id), isTrue);
      expect(inventory.getProducts(), isEmpty);
    });

    test('returns false when deleting an unknown product', () {
      expect(inventory.deleteProduct(999), isFalse);
    });
  });

  group('Stock movements', () {
    test('records stock IN and increases quantity', () {
      inventory.addProduct(sampleProduct(quantity: 10));
      final productId = inventory.getProducts().first.id;

      final result = inventory.recordMovement(
        productId: productId,
        quantity: 5,
        type: 'IN',
      );

      expect(result, isTrue);
      expect(inventory.getProducts().first.quantity, 15);
      expect(inventory.getTransactions().length, 1);
    });

    test('records stock OUT and decreases quantity', () {
      inventory.addProduct(sampleProduct(quantity: 10));
      final productId = inventory.getProducts().first.id;

      final result = inventory.recordMovement(
        productId: productId,
        quantity: 3,
        type: 'OUT',
      );

      expect(result, isTrue);
      expect(inventory.getProducts().first.quantity, 7);
    });

    test('rejects stock OUT when there is insufficient stock', () {
      inventory.addProduct(sampleProduct(quantity: 2));
      final productId = inventory.getProducts().first.id;

      final result = inventory.recordMovement(
        productId: productId,
        quantity: 5,
        type: 'OUT',
      );

      expect(result, isFalse);
      expect(inventory.getProducts().first.quantity, 2);
      expect(inventory.getTransactions(), isEmpty);
    });

    test('rejects zero or negative movement quantity', () {
      inventory.addProduct(sampleProduct());
      final productId = inventory.getProducts().first.id;

      expect(
        inventory.recordMovement(productId: productId, quantity: 0, type: 'IN'),
        isFalse,
      );

      expect(
        inventory.recordMovement(
          productId: productId,
          quantity: -2,
          type: 'OUT',
        ),
        isFalse,
      );
    });

    test('rejects an unknown movement type', () {
      inventory.addProduct(sampleProduct());
      final productId = inventory.getProducts().first.id;

      expect(
        inventory.recordMovement(
          productId: productId,
          quantity: 2,
          type: 'INVALID',
        ),
        isFalse,
      );
    });
  });

  group('Analytics and reports', () {
    test('finds low-stock products', () {
      inventory.addProduct(
        sampleProduct(name: 'Coffee', quantity: 3, minimumStock: 5),
      );
      inventory.addProduct(
        sampleProduct(name: 'Tea', quantity: 20, minimumStock: 5),
      );

      expect(inventory.getLowStockProducts().length, 1);
      expect(inventory.getLowStockProducts().first.name, 'Coffee');
    });

    test('calculates total stock', () {
      inventory.addProduct(sampleProduct(quantity: 10));
      inventory.addProduct(sampleProduct(name: 'Tea', quantity: 20));

      expect(inventory.getTotalStock(), 30);
    });

    test('calculates stock IN and OUT totals', () {
      inventory.addProduct(sampleProduct(quantity: 10));
      final productId = inventory.getProducts().first.id;

      inventory.recordMovement(productId: productId, quantity: 5, type: 'IN');
      inventory.recordMovement(productId: productId, quantity: 3, type: 'OUT');

      final totals = inventory.movementTotals();

      expect(totals['stockIn'], 5);
      expect(totals['stockOut'], 3);
    });

    test('creates a monthly summary', () {
      inventory.addProduct(sampleProduct(quantity: 10));
      final productId = inventory.getProducts().first.id;

      inventory.recordMovement(productId: productId, quantity: 4, type: 'IN');
      inventory.recordMovement(productId: productId, quantity: 2, type: 'OUT');

      final summary = inventory.monthlySummary(DateTime.now());

      expect(summary['stockIn'], 4);
      expect(summary['stockOut'], 2);
      expect(summary['totalProducts'], 1);
      expect(summary['totalStock'], 12);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import '../lib/service/database_service.dart';
import '../lib/service/inventory_service.dart';
import '../lib/model/product.dart';

void main() {
  late DataService dataService;
  late InventoryService inventoryService;

  setUp(() {
    dataService = DataService();
    inventoryService = InventoryService(dataService);

    dataService.addProduct(
      Product(
        id: 1,
        name: 'Coca Cola',
        category: 'Drink',
        price: 1.0,
        quantity: 20,
        
      ),
    );
  });

  group('Stock In Tests', () {
    test('Should reject zero quantity', () {
      final result = inventoryService.stockIn(1, 0);

      expect(result, false);
    });

    test('Should reject negative quantity', () {
      final result = inventoryService.stockIn(1, -5);

      expect(result, false);
    });

    test('Should reject invalid product ID', () {
      final result = inventoryService.stockIn(99, 5);

      expect(result, false);
    });

  });

  group('Stock Out Tests', () {
    test('Should reject quantity greater than available stock', () {
      final result = inventoryService.stockOut(1, 30);

      expect(result, false);
    });

    test('Should reject zero quantity', () {
      final result = inventoryService.stockOut(1, 0);

      expect(result, false);
    });

    test('Should reject negative quantity', () {
      final result = inventoryService.stockOut(1, -3);

      expect(result, false);
    });

  });
}

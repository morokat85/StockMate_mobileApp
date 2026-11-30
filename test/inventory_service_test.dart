import 'package:flutter_test/flutter_test.dart';

import '../lib/service/database_service.dart';
import '../lib/service/inventory_service.dart';
import '../lib/model/product.dart';

void main() {
  // STOCK IN
  test('Should add stock to product', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    dataService.addProduct(
      Product(
        id: 1,
        name: 'Pepsi',
        category: 'Drink',
        price: 1.0,
        quantity: 20,
      ),
    );

    inventoryService.stockIn(1, 5);

    expect(dataService.getProductById(1)?.quantity, 25);
  });

  test('Should not stock in zero quantity', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    dataService.addProduct(
      Product(
        id: 1,
        name: 'Pepsi',
        category: 'Drink',
        price: 1.0,
        quantity: 20,
      ),
    );

    expect(() => inventoryService.stockIn(1, 0), throwsException);
  });

  test('Should not stock in negative quantity', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    dataService.addProduct(
      Product(
        id: 1,
        name: 'Pepsi',
        category: 'Drink',
        price: 1.0,
        quantity: 20,
      ),
    );

    expect(() => inventoryService.stockIn(1, -5), throwsException);
  });

  test('Should not stock in unknown product', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    expect(() => inventoryService.stockIn(99, 5), throwsException);
  });

  // STOCK OUT
  test('Should remove stock from product', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    dataService.addProduct(
      Product(
        id: 1,
        name: 'Pepsi',
        category: 'Drink',
        price: 1.0,
        quantity: 20,
      ),
    );

    inventoryService.stockOut(1, 5);

    expect(dataService.getProductById(1)?.quantity, 15);
  });

  test('Should not stock out zero quantity', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    expect(() => inventoryService.stockOut(1, 0), throwsException);
  });

  test('Should not stock out negative quantity', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    expect(() => inventoryService.stockOut(1, -5), throwsException);
  });

  test('Should not stock out more than available stock', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    dataService.addProduct(
      Product(
        id: 1,
        name: 'Pepsi',
        category: 'Drink',
        price: 1.0,
        quantity: 20,
      ),
    );

    expect(() => inventoryService.stockOut(1, 30), throwsException);
  });

  test('Should not stock out unknown product', () {
    final dataService = DataService();
    final inventoryService = InventoryService(dataService);

    expect(() => inventoryService.stockOut(99, 5), throwsException);
  });
}

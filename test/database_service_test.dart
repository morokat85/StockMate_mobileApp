import 'package:flutter_test/flutter_test.dart';

import '../lib/service/database_service.dart';
import '../lib/model/product.dart';

void main() {
  // ADD PRODUCT
  test('Should add a new product', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: 'Pepsi',
      category: 'Drink',
      price: 1.0,
      quantity: 10,
    );

    dataService.addProduct(product);

    expect(dataService.getAllProducts().length, 1);
  });

  test('Should not add product with empty name', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: '',
      category: 'Drink',
      price: 1.0,
      quantity: 10,
    );

    expect(() => dataService.addProduct(product), throwsException);
  });

  test('Should not add product with invalid price', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: 'Pepsi',
      category: 'Drink',
      price: -1.0,
      quantity: 10,
    );

    expect(() => dataService.addProduct(product), throwsException);
  });

  test('Should not add product with negative quantity', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: 'Pepsi',
      category: 'Drink',
      price: 1.0,
      quantity: -5,
    );

    expect(() => dataService.addProduct(product), throwsException);
  });

  // FIND PRODUCT
  test('Should find product by ID', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: 'Pepsi',
      category: 'Drink',
      price: 1.0,
      quantity: 10,
    );

    dataService.addProduct(product);

    final result = dataService.getProductById(1);

    expect(result?.name, 'Pepsi');
  });

  test('Should return null for unknown product', () {
    final dataService = DataService();

    final result = dataService.getProductById(99);

    expect(result, null);
  });

  // EDIT PRODUCT
  test('Should update an existing product', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: 'Pepsi',
      category: 'Drink',
      price: 1.0,
      quantity: 10,
    );

    dataService.addProduct(product);

    final updatedProduct = Product(
      id: 1,
      name: 'Coca Cola',
      category: 'Drink',
      price: 1.5,
      quantity: 20,
    );

    dataService.updateProduct(updatedProduct);

    expect(dataService.getProductById(1)?.name, 'Coca Cola');
  });

  // DELETE PRODUCT
  test('Should delete an existing product', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: 'Pepsi',
      category: 'Drink',
      price: 1.0,
      quantity: 10,
    );

    dataService.addProduct(product);
    dataService.deleteProduct(1);

    expect(dataService.getAllProducts().length, 0);
  });

  test('Should not delete a product that does not exist', () {
    final dataService = DataService();

    expect(() => dataService.deleteProduct(99), throwsException);
  });

  // SEARCH PRODUCT
  test('Should find product by name', () {
    final dataService = DataService();

    final product = Product(
      id: 1,
      name: 'Pepsi',
      category: 'Drink',
      price: 1.0,
      quantity: 10,
    );

    dataService.addProduct(product);

    final result = dataService.searchProduct('Pepsi');

    expect(result.length, 1);
  });

  test('Should not search with empty text', () {
    final dataService = DataService();

    expect(() => dataService.searchProduct(''), throwsException);
  });
}

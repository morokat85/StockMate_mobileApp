import 'package:flutter_test/flutter_test.dart';

import '../lib/service/database_service.dart';
import '../lib/model/product.dart';

void main() {
  late DataService dataService;

  setUp(() {
    dataService = DataService();
  });

  test('Should add a new product', () {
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

  test('Should find product by ID', () {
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
    final result = dataService.getProductById(99);

    expect(result, null);
  });

}

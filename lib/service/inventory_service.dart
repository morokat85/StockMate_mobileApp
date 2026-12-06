import '../model/product.dart';
import 'database_service.dart';
import '../model/stock_transaction.dart';

class InventoryService {
  final DataService dataService;
  List<StockTransaction> transactions = [];

  InventoryService(this.dataService);

  bool stockIn(int productId, int quantity) {
    if (quantity <= 0) {
      return false;
    }

    final product = dataService.getProductById(productId);

    if (product == null) {
      return false;
    }

    final updatedProduct = Product(
      id: product.id,
      name: product.name,
      category: product.category,
      price: product.price,
      quantity: product.quantity + quantity,
    );

    dataService.updateProduct(updatedProduct);

    transactions.add(
      StockTransaction(
        productId: productId,
        quantity: quantity,
        type: 'Stock-In',
        date: DateTime.now(),
      ),
    );

    return true;
  }

  bool stockOut(int productId, int quantity) {
    if (quantity <= 0) {
      return false;
    }

    final product = dataService.getProductById(productId);

    if (product == null) {
      return false;
    }

    if (product.quantity < quantity) {
      return false;
    }

    final updatedProduct = Product(
      id: product.id,
      name: product.name,
      category: product.category,
      price: product.price,
      quantity: product.quantity - quantity,
    );

    dataService.updateProduct(updatedProduct);

    transactions.add(
      StockTransaction(
        productId: productId,
        quantity: quantity,
        type: 'Stock-Out',
        reason: 'Sold',
        date: DateTime.now(),
      ),
    );

    return true;
  }

  int getCurrentStock(int productId) {
    final product = dataService.getProductById(productId);

    if (product == null) {
      return 0;
    }

    return product.quantity;
  }
}

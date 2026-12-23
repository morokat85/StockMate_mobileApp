import '../model/product.dart';
import '../model/stock_transaction.dart';


class InventoryService {

  List<Product> products = [];
  List<StockTransaction> transactions = [];

  int nextProductId = 1;
  int nextTransactionId = 1;

  List<Product> getProducts() {
    return products;

  }

  List<StockTransaction> getTransactions() {
    return transactions;
    
  }

  bool addProduct(Product product) {
    if (product.name == '' ||
        product.price < 0 ||
        product.quantity < 0 ||
        product.minimumStock < 0) {
      return false;
    }

    Product newProduct = Product(
      id: nextProductId,
      name: product.name,
      category: product.category,
      price: product.price,
      quantity: product.quantity,
      minimumStock: product.minimumStock,
      imagePath: product.imagePath,
    );

    products.add(newProduct);
    nextProductId = nextProductId + 1;
    return true;
  }

  bool updateProduct(Product updatedProduct) {
    for (int i = 0; i < products.length; i++) {
      if (products[i].id == updatedProduct.id) {
        if (updatedProduct.name == '' ||
            updatedProduct.price < 0 ||
            updatedProduct.minimumStock < 0) {
          return false;
        }

        products[i].name = updatedProduct.name;
        products[i].category = updatedProduct.category;
        products[i].price = updatedProduct.price;
        products[i].minimumStock = updatedProduct.minimumStock;
        products[i].imagePath = updatedProduct.imagePath;
        return true;
      }
    }
    return false;
  }

  bool deleteProduct(int id) {
    for (int i = 0; i < products.length; i++) {
      if (products[i].id == id) {
        products.removeAt(i);
        return true;
      }
    }
    return false;
  }

  bool recordMovement({
    required int productId,
    required int quantity,
    required String type,
    String note = '',
  }) {
    if (quantity <= 0) {
      return false;
    }

    if (type != 'IN' && type != 'OUT') {
      return false;
    }

    for (int i = 0; i < products.length; i++) {
      if (products[i].id == productId) {
        if (type == 'OUT' && products[i].quantity < quantity) {
          return false;
        }

        if (type == 'IN') {
          products[i].quantity = products[i].quantity + quantity;
        } else {
          products[i].quantity = products[i].quantity - quantity;
        }

        StockTransaction transaction = StockTransaction(
          id: nextTransactionId,
          productId: products[i].id,
          productName: products[i].name,
          quantity: quantity,
          type: type,
          createdAt: DateTime.now(),
          note: note,
        );

        transactions.add(transaction);
        nextTransactionId = nextTransactionId + 1;
        return true;
      }
    }
    return false;
  }

  List<Product> getLowStockProducts() {
    List<Product> lowProducts = [];
    for (int i = 0; i < products.length; i++) {
      if (products[i].quantity <= products[i].minimumStock) {
        lowProducts.add(products[i]);
      }
    }
    return lowProducts;
  }

  int getTotalStock() {
    int total = 0;
    for (int i = 0; i < products.length; i++) {
      total = total + products[i].quantity;
    }
    return total;
  }

  Map<String, int> movementTotals() {
    int stockIn = 0;
    int stockOut = 0;

    for (int i = 0; i < transactions.length; i++) {
      if (transactions[i].type == 'IN') {
        stockIn = stockIn + transactions[i].quantity;
      } else if (transactions[i].type == 'OUT') {
        stockOut = stockOut + transactions[i].quantity;
      }
    }

    return {'stockIn': stockIn, 'stockOut': stockOut};
  }

  Map<String, dynamic> monthlySummary(DateTime month) {
    int stockIn = 0;
    int stockOut = 0;

    for (int i = 0; i < transactions.length; i++) {
      if (transactions[i].createdAt.year == month.year &&
          transactions[i].createdAt.month == month.month) {
        if (transactions[i].type == 'IN') {
          stockIn = stockIn + transactions[i].quantity;
        } else if (transactions[i].type == 'OUT') {
          stockOut = stockOut + transactions[i].quantity;
        }
      }
    }

    return {
      'month': month,
      'stockIn': stockIn,
      'stockOut': stockOut,
      'totalProducts': products.length,
      'totalStock': getTotalStock(),
      'lowStockCount': getLowStockProducts().length,
    };
  }
}

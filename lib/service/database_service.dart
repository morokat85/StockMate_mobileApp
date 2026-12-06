import '../model/product.dart';

class DataService {
  final List<Product> products = [];

  List<Product> getAllProducts() {
    return List.unmodifiable(products);
  }

  void addProduct(Product product) {
    products.add(product);
  }

  Product? getProductById(int id) {
    try {
      return products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  void updateProduct(Product updatedProduct) {

    final index = products.indexWhere((p) => p.id == updatedProduct.id);

    if (index != -1) {
      products[index] = updatedProduct;
    }
  }


  void deleteProduct(int id) {

    products.removeWhere((p) => p.id == id);
  }
}

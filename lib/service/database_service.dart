import '../model/product.dart';

class DataService {
  final List<Product> _products = [];

  List<Product> getAllProducts() {
    return List.unmodifiable(_products);
  }

  void addProduct(Product product) {
    _products.add(product);
  }

  Product? getProductById(int id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  void updateProduct(Product updatedProduct) {

    final index = _products.indexWhere((p) => p.id == updatedProduct.id);

    if (index != -1) {
      _products[index] = updatedProduct;
    }
  }


  void deleteProduct(int id) {

    _products.removeWhere((p) => p.id == id);
  }
}

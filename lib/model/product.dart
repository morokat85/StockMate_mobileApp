
class Product {
  final int id;
  String name;
  String category;
  double price;
  int quantity;
  int minimumStock;
  String? imagePath;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    this.minimumStock = 5,
    this.imagePath,
  });

  bool get isLowStock {
    if (quantity <= minimumStock) {
      return true;
    }
    return false;
  }
}


class StockTransaction {
  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final String type;
  final DateTime createdAt;
  final String note;

  StockTransaction({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.type,
    required this.createdAt,
    this.note = '',
  });
}

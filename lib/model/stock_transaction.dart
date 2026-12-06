class StockTransaction {
  final int productId;
  final int quantity;
  final String type;
  final String? reason;
  final DateTime date;

  StockTransaction({
    required this.productId,
    required this.quantity,
    required this.type,
    this.reason,
    required this.date,
  });
}

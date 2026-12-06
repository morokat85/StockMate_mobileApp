import 'package:flutter_test/flutter_test.dart';

import '../lib/model/stock_transaction.dart';
import '../lib/service/stock_report_service.dart';

void main() {
  test('Should calculate stock report', () {
    final service = StockReportService();

    final transactions = [
      StockTransaction(
        productId: 1,
        quantity: 30,
        type: 'Stock-In',
        date: DateTime(2026, 12, 5),
      ),
      StockTransaction(
        productId: 1,
        quantity: 10,
        type: 'Stock-Out',
        reason: 'Sold',
        date: DateTime(2026, 12, 6),
      ),
    ];

    final report = service.createReport(
      1,
      transactions,
      100,
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 31),
    );

    expect(report.totalStockIn, 30);
    expect(report.totalStockOut, 10);
    expect(report.closingStock, 120);
  });
}

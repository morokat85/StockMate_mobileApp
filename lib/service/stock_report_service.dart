import '../model/stock_transaction.dart';
import '../model/stock_report.dart';

class StockReportService {
  StockReport createReport(
    int productId,
    List<StockTransaction> transactions,
    int openingStock,
    DateTime startDate,
    DateTime endDate,
  ) {
    int totalStockIn = 0;
    int totalStockOut = 0;

    for (var transaction in transactions) {
      if (transaction.productId == productId &&!transaction.date.isBefore(startDate) &&!transaction.date.isAfter(endDate)) {
        if (transaction.type == 'Stock-In') {
          totalStockIn += transaction.quantity;
        }

        if (transaction.type == 'Stock-Out') {
          totalStockOut += transaction.quantity;
        }
      }
    }

    int closingStock = openingStock + totalStockIn - totalStockOut;

    return StockReport(
      totalStockIn: totalStockIn,
      totalStockOut: totalStockOut,
      openingStock: openingStock,
      closingStock: closingStock,
    );
  }
}

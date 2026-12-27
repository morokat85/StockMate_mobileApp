import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../model/stock_transaction.dart';
import '../../service/inventory_service.dart';


class AnalyticsScreen extends StatefulWidget {
  final InventoryService inventory;

  const AnalyticsScreen({super.key, required this.inventory});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    Map<String, int> totals = widget.inventory.movementTotals();

    int stockIn = totals['stockIn'] ?? 0;
    int stockOut = totals['stockOut'] ?? 0;

    List<Product> products = widget.inventory.getLowStockProducts();
    List<StockTransaction> transactions = widget.inventory.getTransactions();

    // Prepare the last 7 days for the chart.
    List<DateTime> dates = [];
    List<int> dailyStockIn = [];
    List<int> dailyStockOut = [];

    DateTime today = DateTime.now();
    DateTime todayOnly = DateTime(today.year, today.month, today.day);

    for (int i = 6; i >= 0; i--) {
      DateTime date = todayOnly.subtract(Duration(days: i));
      dates.add(date);

      int inTotal = 0;
      int outTotal = 0;

      for (int j = 0; j < transactions.length; j++) {
        StockTransaction transaction = transactions[j];

        if (transaction.createdAt.year == date.year &&
            transaction.createdAt.month == date.month &&
            transaction.createdAt.day == date.day) {
          if (transaction.type == 'IN') {
            inTotal = inTotal + transaction.quantity;
          } else if (transaction.type == 'OUT') {
            outTotal = outTotal + transaction.quantity;
          }
        }
      }

      dailyStockIn.add(inTotal);
      dailyStockOut.add(outTotal);
    }

    // Create chart bars.
    List<BarChartGroupData> chartGroups = [];

    for (int i = 0; i < dates.length; i++) {
      chartGroups.add(
        BarChartGroupData(
          x: i,
          barsSpace: 4,
          barRods: [
            BarChartRodData(
              toY: dailyStockIn[i].toDouble(),
              color: Colors.green,
              width: 8,
              borderRadius: BorderRadius.circular(3),
            ),
            BarChartRodData(
              toY: dailyStockOut[i].toDouble(),
              color: Colors.deepOrange,
              width: 8,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      );
    }

    // Prepare low-stock product cards.
    List<Widget> lowStockCards = [];

    for (int i = 0; i < products.length; i++) {
      Product product = products[i];

      lowStockCards.add(
        Card(
          child: ListTile(
            leading: const Icon(Icons.warning_amber, color: Colors.orange),
            title: Text(product.name),
            subtitle: Text(
              'Current: ${product.quantity} • Minimum: ${product.minimumStock}',
            ),
            trailing: const Text(
              'Restock',
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [
          IconButton(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _summaryCard('Stock In', stockIn, Colors.green)),
              const SizedBox(width: 10),
              Expanded(
                child: _summaryCard('Stock Out', stockOut, Colors.deepOrange),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Daily stock movement (last 7 days)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          // Chart legend.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendItem('Stock In', Colors.green),
              const SizedBox(width: 20),
              _legendItem('Stock Out', Colors.deepOrange),
            ],
          ),

          // Daily stock movement chart.
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                barGroups: chartGroups,
                groupsSpace: 12,
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();

                        if (index < 0 || index >= dates.length) {
                          return const SizedBox();
                        }

                        String day = dates[index].day.toString().padLeft(
                          2,
                          '0',
                        );

                        String month = dates[index].month.toString().padLeft(
                          2,
                          '0',
                        );

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '$day/$month',
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: true),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Low-stock products (${products.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          if (products.isEmpty)
            const Card(child: ListTile(title: Text('No low-stock products.')))
          else
            ...lowStockCards,
        ],
      ),
    );
  }

  // Show Stock In and Stock Out legend.
  Widget _legendItem(String title, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 5),
        Text(title, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // Show total stock movement.
  Widget _summaryCard(String title, int value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 8),
            Text(
              '$value units',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

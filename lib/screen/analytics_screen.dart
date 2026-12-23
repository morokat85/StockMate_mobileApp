import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../model/product.dart';
import '../service/inventory_service.dart';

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

    List<Widget> lowStockCards = [];
    for (int i = 0; i < products.length; i++) {
      Product product = products[i];
      lowStockCards.add(Card(
        child: ListTile(
          leading: const Icon(Icons.warning_amber, color: Colors.orange),
          title: Text(product.name),
          subtitle: Text('Current: ${product.quantity} • Minimum: ${product.minimumStock}'),
          trailing: const Text('Restock', style: TextStyle(color: Colors.blue)),
        ),
      ));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [IconButton(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            Expanded(child: _summaryCard('Stock In', stockIn, Colors.green)),
            const SizedBox(width: 10),
            Expanded(child: _summaryCard('Stock Out', stockOut, Colors.deepOrange)),
          ]),
          const SizedBox(height: 20),
          const Text('All-time stock movement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(
            height: 230,
            child: BarChart(BarChartData(
              barGroups: [
                BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: stockIn.toDouble(), color: Colors.green, width: 38)]),
                BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: stockOut.toDouble(), color: Colors.deepOrange, width: 38)]),
              ],
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
                  if (value == 0) return const Text('Stock In');
                  return const Text('Stock Out');
                })),
              ),
              borderData: FlBorderData(show: false),
            )),
          ),
          const SizedBox(height: 12),
          Text('Low-stock products (${products.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (products.isEmpty)
            const Card(child: ListTile(title: Text('No low-stock products.')))
          else
            ...lowStockCards,
        ],
      ),
    );
  }

  Widget _summaryCard(String title, int value, Color color) {
    return Card(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title),
        const SizedBox(height: 8),
        Text('$value units', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
      ]),
    ));
  }
}

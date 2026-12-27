import 'package:flutter/material.dart';

import '../../service/inventory_service.dart';

class ReportScreen extends StatefulWidget {
  final InventoryService inventory;
  const ReportScreen({super.key, required this.inventory});

@override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime selectedMonth = DateTime.now();

  Future<void> chooseMonth() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      setState(() {
        selectedMonth = DateTime(picked.year, picked.month);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> report = widget.inventory.monthlySummary(
      selectedMonth,
    );
    String monthName = _getMonthName(selectedMonth.month);

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Report')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              title: const Text('Selected month'),
              subtitle: Text('$monthName ${selectedMonth.year}'),
              trailing: IconButton(
                onPressed: chooseMonth,
                icon: const Icon(Icons.calendar_month),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _reportRow(
            'Total stock received',
            '${report['stockIn']} units',
            Colors.green,
          ),
          _reportRow(
            'Total stock sold / removed',
            '${report['stockOut']} units',
            Colors.deepOrange,
          ),
          _reportRow(
            'Registered products now',
            '${report['totalProducts']}',
            Colors.blue,
          ),
          _reportRow(
            'Low-stock products now',
            '${report['lowStockCount']}',
            Colors.orange,
          ),
          const SizedBox(height: 18),
          const Text(
            'How to read this report',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Stock received and stock sold/removed are totals recorded during the selected month. Product count and low-stock count show the current inventory, not historical month-end values.',
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    if (month == 1) return 'January';
    if (month == 2) return 'February';
    if (month == 3) return 'March';
    if (month == 4) return 'April';
    if (month == 5) return 'May';
    if (month == 6) return 'June';
    if (month == 7) return 'July';
    if (month == 8) return 'August';
    if (month == 9) return 'September';
    if (month == 10) return 'October';
    if (month == 11) return 'November';
    return 'December';
  }

  Widget _reportRow(String label, String value, Color color) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }
}

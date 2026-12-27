import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../service/inventory_service.dart';
import '../widget/button/app_bottom_navigation.dart';
import 'analytics_screen.dart';
import 'product_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

@override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final InventoryService inventory = InventoryService();

@override
  Widget build(BuildContext context) {
    final screens = [
      _DashboardScreen(
        inventory: inventory,
        onOpenStock: () {
          setState(() {
            selectedIndex = 2;
          });
        },
      ),
      ProductScreen(inventory: inventory),
      AnalyticsScreen(inventory: inventory),
      ReportScreen(inventory: inventory),
    ];

    return Scaffold(
      body: SafeArea(child: screens[selectedIndex]),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}

class _DashboardScreen extends StatefulWidget {
  final InventoryService inventory;
  final VoidCallback onOpenStock;

  const _DashboardScreen({required this.inventory, required this.onOpenStock});

  @override
  State<_DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<_DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    List<Product> products = widget.inventory.getProducts();

    int total = 0;
    int low = 0;

    // Calculate total stock and low-stock products.
    for (int i = 0; i < products.length; i++) {
      total = total + products[i].quantity;

      if (products[i].quantity <= products[i].minimumStock) {
        low = low + 1;
      }
    }

    // Show up to 8 products.
    List<Widget> productCards = [];

    int limit = products.length;

    if (limit > 8) {
      limit = 8;
    }

    for (int i = 0; i < limit; i++) {
      Product product = products[i];

      productCards.add(
        Card(
          child: ListTile(
            title: Text(product.name),
            subtitle: Text(product.category),
            trailing: Text(
              '${product.quantity} units',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: product.quantity <= product.minimumStock
                    ? Colors.red
                    : Colors.green,
              ),
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'StockMate',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),

        const Text('Inventory dashboard'),

        const SizedBox(height: 18),

        // First row of dashboard cards.
        Row(
          children: [
            Expanded(
              child: _card('Products', '${products.length}', Icons.inventory_2),
            ),
            Expanded(child: _card('Total units', '$total', Icons.warehouse)),
          ],
        ),

        // Second row of dashboard cards.
        Row(
          children: [
            Expanded(child: _card('Low stock', '$low', Icons.warning_amber)),
            Expanded(
              child: _card(
                'Stock',
                'View',
                Icons.analytics,
                widget.onOpenStock,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        const Text(
          'Product overview',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        // Display products.
        if (products.isEmpty)
          const Card(
            child: ListTile(
              title: Text('No products yet'),
              subtitle: Text('Go to Products and add your first item.'),
            ),
          )
        else
          ...productCards,
      ],
    );
  }

  // Dashboard card.
  Widget _card(
    String title,
    String value,
    IconData icon, [
    VoidCallback? onTap,
  ]) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.blue, size: 25),

            const SizedBox(height: 5),

            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            Text(title),
          ],
        ),
      ),
    );
  }
}

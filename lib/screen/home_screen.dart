import 'package:flutter/material.dart';
import '../model/product.dart';
import '../service/inventory_service.dart';
import '../UI/app_bottom_navigation.dart';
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

  const _DashboardScreen({
    required this.inventory,
    required this.onOpenStock,
  });

  @override
  State<_DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<_DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    List<Product> products = widget.inventory.getProducts();
    int total = 0;
    int low = 0;

    for (int i = 0; i < products.length; i++) {
      total = total + products[i].quantity;
      if (products[i].quantity <= products[i].minimumStock) {
        low = low + 1;
      }
    }

    List<Widget> productCards = [];
    int limit = products.length;
    if (limit > 8) limit = 8;

    for (int i = 0; i < limit; i++) {
      Product product = products[i];
      productCards.add(Card(
        child: ListTile(
          title: Text(product.name),
          subtitle: Text(product.category),
          trailing: Text(
            '${product.quantity} units',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: product.quantity <= product.minimumStock
                  ? Colors.red : Colors.green,
            ),
          ),
        ),
      ));
    }

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('StockMate', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const Text('Inventory dashboard'),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.45,
          children: [
            _card('Products', '${products.length}', Icons.inventory_2),
            _card('Total units', '$total', Icons.warehouse),
            _card('Low stock', '$low', Icons.warning_amber),
            _card('Stock', 'View', Icons.analytics, onTap: widget.onOpenStock),
          ],
        ),
        const SizedBox(height: 14),
        const Text('Product overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (products.isEmpty)
          const Card(child: ListTile(title: Text('No products yet'), subtitle: Text('Go to Products and add your first item.')))
        else
          ...productCards,
      ],
    );
  }

  Widget _card(String title, String value, IconData icon, {VoidCallback? onTap}) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title, style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}

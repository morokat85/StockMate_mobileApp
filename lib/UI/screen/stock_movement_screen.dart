import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../service/inventory_service.dart';


class StockMovementScreen extends StatefulWidget {
   final InventoryService inventory;
    final Product product;
    const StockMovementScreen({
    super.key,
    required this.inventory,
    required this.product,
  });

@override
  State<StockMovementScreen> createState() => _StockMovementScreenState();
}

class _StockMovementScreenState extends State<StockMovementScreen> {
    final TextEditingController quantityController = TextEditingController();
    final TextEditingController noteController = TextEditingController();
    String movementType = 'IN';

  @override
  void dispose() {
    quantityController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void saveMovement() {
    int? quantity = int.tryParse(quantityController.text);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a quantity greater than zero.')),
      );
      return;
    }

    bool success = widget.inventory.recordMovement(
      productId: widget.product.id,
      quantity: quantity,
      type: movementType,
      note: noteController.text,
    );

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save movement. Check the available stock and quantity.',
          ),
        ),
      );
    }
  }

@override
Widget build(BuildContext context) {
  int currentQuantity = widget.product.quantity;
      List<Product> allProducts = widget.inventory.getProducts();
      for (int i = 0; i < allProducts.length; i++) {
      if (allProducts[i].id == widget.product.id) {
        currentQuantity = allProducts[i].quantity;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              title: const Text('Current stock'),
              trailing: Text(
                '$currentQuantity units',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'IN',
                label: Text('Stock In'),
                icon: Icon(Icons.add),
              ),
              ButtonSegment(
                value: 'OUT',
                label: Text('Stock Out'),
                icon: Icon(Icons.remove),
              ),
            ],
            selected: {movementType},
            onSelectionChanged: (value) {
              setState(() {
                movementType = value.first;
              });
            },
          ),
          const SizedBox(height: 18),
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Quantity'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'Example: daily sales',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: saveMovement,
            child: const Text('Save movement'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Staff can enter the total received or sold quantity at the end of the day.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

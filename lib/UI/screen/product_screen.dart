import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../model/product.dart';
import '../../service/inventory_service.dart';
import 'stock_movement_screen.dart';

class ProductScreen extends StatefulWidget {
  final InventoryService inventory;
  const ProductScreen({super.key, required this.inventory});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  void refreshProducts() {
    setState(() {});
  }

  Future<void> openProductForm({Product? product}) async {
    Product? result = await showDialog<Product>(
      context: context,
      builder: (context) => ProductFormDialog(product: product),
    );

    if (result == null) return;

    bool success = false;
    if (product == null) {
      success = widget.inventory.addProduct(result);
    } else {
      Product updatedProduct = Product(
        id: product.id,
        name: result.name,
        category: result.category,
        price: result.price,
        quantity: product.quantity,
        minimumStock: result.minimumStock,
        imagePath: result.imagePath,
      );
      success = widget.inventory.updateProduct(updatedProduct);
    }

    if (success) {
      refreshProducts();
    }
  }

  Future<void> deleteProduct(Product product) async {
    bool? answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Are you sure you want to delete ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (answer == true) {
      widget.inventory.deleteProduct(product.id);
      refreshProducts();
    }
  }

  void openStockMovement(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            StockMovementScreen(inventory: widget.inventory, product: product),
      ),
    ).then((value) {
      refreshProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Product> products = widget.inventory.getProducts();

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openProductForm(),
        child: const Icon(Icons.add),
      ),
      body: products.isEmpty
          ? const Center(child: Text('No products. Add your first product.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 90, top: 8),
              itemCount: products.length,
              itemBuilder: (context, index) {
                Product product = products[index];
                bool isLow = product.quantity <= product.minimumStock;
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: ListTile(
                    title: Text(product.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${product.category} • \$${product.price.toStringAsFixed(2)}',
                        ),
                        Text(
                          'Stock: ${product.quantity} • ${isLow ? "Low stock" : "In stock"}',
                          style: TextStyle(
                            color: isLow ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),
                    leading: CircleAvatar(
                      backgroundImage: product.imagePath == null
                          ? null
                          : FileImage(File(product.imagePath!)),
                      child: product.imagePath == null
                          ? Text(
                              product.name.isEmpty
                                  ? '?'
                                  : product.name[0].toUpperCase(),
                            )
                          : null,
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') openProductForm(product: product);
                        if (value == 'delete') deleteProduct(product);
                        if (value == 'movement') openStockMovement(product);
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'movement',
                          child: Text('Record stock movement'),
                        ),
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit product'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete product'),
                        ),
                      ],
                    ),
                    onTap: () => openStockMovement(product),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}

class ProductFormDialog extends StatefulWidget {
  final Product? product;
  const ProductFormDialog({super.key, this.product});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final ImagePicker picker = ImagePicker();
  late TextEditingController nameController;
  late TextEditingController categoryController;
  late TextEditingController priceController;
  late TextEditingController quantityController;
  late TextEditingController minimumController;
  String? selectedImagePath;

  @override
  void initState() {
    super.initState();
    Product? product = widget.product;
    nameController = TextEditingController(
      text: product == null ? '' : product.name,
    );
    categoryController = TextEditingController(
      text: product == null ? '' : product.category,
    );
    priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );
    quantityController = TextEditingController(
      text: product == null ? '0' : product.quantity.toString(),
    );
    minimumController = TextEditingController(
      text: product == null ? '5' : product.minimumStock.toString(),
    );
    selectedImagePath = product == null ? null : product.imagePath;
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    priceController.dispose();
    quantityController.dispose();
    minimumController.dispose();
    super.dispose();
  }

  Future<void> choosePicture() async {
    XFile? picture = await picker.pickImage(source: ImageSource.gallery);
    if (picture != null) {
      setState(() {
        selectedImagePath = picture.path;
      });
    }
  }

  void saveProduct() {
    String name = nameController.text;
    String category = categoryController.text;
    double? price = double.tryParse(priceController.text);
    int? quantity = int.tryParse(quantityController.text);
    int? minimum = int.tryParse(minimumController.text);

    if (name == '' ||
        category == '' ||
        price == null ||
        price < 0 ||
        quantity == null ||
        quantity < 0 ||
        minimum == null ||
        minimum < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid information in every field.'),
        ),
      );
      return;
    }

    Product newProduct = Product(
      id: widget.product == null ? 0 : widget.product!.id,
      name: name,
      category: category,
      price: price,
      quantity: quantity,
      minimumStock: minimum,
      imagePath: selectedImagePath,
    );
    Navigator.pop(context, newProduct);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Add product' : 'Edit product'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: choosePicture,
              child: CircleAvatar(
                radius: 45,
                backgroundImage: selectedImagePath == null
                    ? null
                    : FileImage(File(selectedImagePath!)),
                child: selectedImagePath == null
                    ? const Icon(Icons.add_a_photo, size: 30)
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Tap to add product picture'),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Product name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price'),
            ),
            if (widget.product == null) ...[
              const SizedBox(height: 10),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Opening stock quantity',
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: minimumController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Low-stock threshold',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: saveProduct, child: const Text('Save')),
      ],
    );
  }
}

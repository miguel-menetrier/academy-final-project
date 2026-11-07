import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/product.dart';
import 'order_carrier_select_page.dart';
import 'providers/order_detail_provider.dart';

class OrderSelectProductsPage extends StatefulWidget {
  const OrderSelectProductsPage({super.key});

  @override
  State<OrderSelectProductsPage> createState() =>
      _OrderSelectProductsPageState();
}

class _OrderSelectProductsPageState extends State<OrderSelectProductsPage> {
  void _showItemConfigDialog(
    BuildContext context,
    Product product, {
    int initialQty = 1,
    double initialDiscount = 0.0,
  }) {
    final provider = context.read<OrderDetailProvider>();
    final qtyController = TextEditingController(text: initialQty.toString());
    final discountController = TextEditingController(
      text: initialDiscount.toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unit Price: R\$ ${product.price.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: discountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Discount Percentage (%)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text) ?? 1;
              final discount = double.tryParse(discountController.text) ?? 0.0;

              if (qty <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Quantity must be greater than zero.'),
                  ),
                );
                return;
              }
              if (discount < 0 || discount > 100) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Discount must be between 0% and 100%.'),
                  ),
                );
                return;
              }

              provider.addOrUpdateItem(product, qty, discount);
              Navigator.of(ctx).pop();
            },
            child: const Text('Add to Order'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Order - Step 2: Products')),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          if (provider.products.isEmpty) {
            return const Center(
              child: Text(
                'No products found in the catalog.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return Column(
            children: [
              // Selected Items Preview Header
              if (provider.selectedItems.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: Colors.blue[50],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Items Added: ${provider.selectedItems.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Subtotal: R\$ ${provider.netTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

              // Products Catalog List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12.0),
                  itemCount: provider.products.length,
                  itemBuilder: (context, index) {
                    final product = provider.products[index];
                    final matchingItems = provider.selectedItems.where(
                      (item) => item.product.id == product.id,
                    );
                    final existingItem = matchingItems.isEmpty
                        ? null
                        : matchingItems.first;

                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4.0),
                      child: ListTile(
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Brand: ${product.brand} | Price: R\$ ${product.price.toStringAsFixed(2)}',
                        ),
                        trailing: existingItem != null
                            ? Chip(
                                label: Text(
                                  '${existingItem.quantity}x (${existingItem.discountPercentage}% off)',
                                ),
                                backgroundColor: Colors.green[100],
                              )
                            : const Icon(Icons.add_shopping_cart),
                        onTap: () => _showItemConfigDialog(
                          context,
                          product,
                          initialQty: existingItem?.quantity ?? 1,
                          initialDiscount:
                              existingItem?.discountPercentage ?? 0.0,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          return Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: provider.selectedItems.isEmpty
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: provider,
                            child: const OrderCarrierSelectPage(),
                          ),
                        ),
                      );
                    },
              child: const Text(
                'Proceed to Carrier Selection',
                style: TextStyle(fontSize: 16),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/product.dart';
import '../../../../l10n/app_localizations.dart';
import 'order_carrier_select_page.dart';
import 'providers/order_detail_provider.dart';

/// Step in the order flow where the user selects [Product] items and sets
/// quantity and discount percentage for each.
class OrderSelectProductsPage extends StatefulWidget {
  /// Creates an [OrderSelectProductsPage].
  const OrderSelectProductsPage({super.key});

  @override
  State<OrderSelectProductsPage> createState() =>
      _OrderSelectProductsPageState();
}

class _OrderSelectProductsPageState extends State<OrderSelectProductsPage> {
  static const double _minDiscountPercentage = 0.0;
  static const double _maxDiscountPercentage = 100.0;

  void _navigateToCarrierSelect(
      BuildContext context,
      OrderDetailProvider provider,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const OrderCarrierSelectPage(),
        ),
      ),
    );
  }

  Future<void> _showItemConfigDialog(
      BuildContext context,
      Product product, {
        int initialQty = 1,
        double initialDiscount = 0.0,
      }) async {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<OrderDetailProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final qtyController = TextEditingController(text: initialQty.toString());
    final discountController = TextEditingController(
      text: initialDiscount.toString(),
    );

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(product.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.unitPriceLabel(product.price.toStringAsFixed(2)),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: loc.quantityLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: discountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: loc.discountPercentageLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(loc.cancelAction),
            ),
            ElevatedButton(
              onPressed: () {
                final qty = int.tryParse(qtyController.text.trim()) ?? 1;
                final normalizedDiscount = discountController.text
                    .trim()
                    .replaceAll(',', '.');
                final discount = double.tryParse(normalizedDiscount) ?? 0.0;

                if (qty <= 0) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(loc.quantityMustBeGreaterThanZero)),
                  );
                  return;
                }
                if (discount < _minDiscountPercentage ||
                    discount > _maxDiscountPercentage) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(loc.discountMustBeBetweenZeroAndHundred),
                    ),
                  );
                  return;
                }

                provider.addOrUpdateItem(product, qty, discount);
                Navigator.of(dialogContext).pop();
              },
              child: Text(loc.addToOrderButton),
            ),
          ],
        ),
      );
    } finally {
      qtyController.dispose();
      discountController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(loc.orderSelectProductsTitle)),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          if (provider.products.isEmpty) {
            return Center(
              child: Text(
                loc.noProductsInCatalog,
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }

          return Column(
            children: [
              if (provider.selectedItems.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: colorScheme.primaryContainer,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.itemsAddedLabel(provider.selectedItems.length),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        loc.subtotalLabel(provider.netTotal.toStringAsFixed(2)),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12.0),
                  itemCount: provider.products.length,
                  itemBuilder: (context, index) {
                    final product = provider.products[index];
                    OrderDetailItemDraft? existingItem;
                    for (final item in provider.selectedItems) {
                      if (item.product.id == product.id) {
                        existingItem = item;
                        break;
                      }
                    }

                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4.0),
                      child: ListTile(
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          loc.productCatalogSubtitle(
                            product.brand,
                            product.price.toStringAsFixed(2),
                          ),
                        ),
                        trailing: existingItem != null
                            ? Chip(
                          label: Text(
                            loc.selectedItemChipLabel(
                              existingItem.quantity,
                              existingItem.discountPercentage.toString(),
                            ),
                            style: TextStyle(
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                          backgroundColor: colorScheme.secondaryContainer,
                          side: BorderSide.none,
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
            color: colorScheme.surface,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: provider.selectedItems.isEmpty
                  ? null
                  : () => _navigateToCarrierSelect(context, provider),
              child: Text(
                loc.proceedToCarrierSelectionButton,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          );
        },
      ),
    );
  }
}
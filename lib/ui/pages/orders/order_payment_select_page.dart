import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/order.dart';
import 'providers/order_detail_provider.dart';

class OrderPaymentSelectPage extends StatefulWidget {
  const OrderPaymentSelectPage({super.key});

  @override
  State<OrderPaymentSelectPage> createState() => _OrderPaymentSelectPageState();
}

class _OrderPaymentSelectPageState extends State<OrderPaymentSelectPage> {
  late TextEditingController _paymentNotesController;
  late TextEditingController _orderNotesController;
  late TextEditingController _deliveryDateController;

  @override
  void initState() {
    super.initState();
    final provider = context.read<OrderDetailProvider>();
    _paymentNotesController = TextEditingController(
      text: provider.paymentNotes,
    );
    _orderNotesController = TextEditingController(text: provider.orderNotes);
    _deliveryDateController = TextEditingController(
      text: provider.deliveryDate ?? '',
    );
  }

  @override
  void dispose() {
    _paymentNotesController.dispose();
    _orderNotesController.dispose();
    _deliveryDateController.dispose();
    super.dispose();
  }

  Future<void> _saveOrder(BuildContext context) async {
    final provider = context.read<OrderDetailProvider>();
    final success = await provider.saveOrder();
    if (success && mounted) {
      // Pop all order creation pages back to OrdersListPage
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Order - Step 4: Payment & Review')),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (provider.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Text(
                      provider.errorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),

                // Order Header Summary (Customer & Carrier)
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Details Summary',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Icon(
                              Icons.person,
                              size: 18,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Customer: ${provider.selectedClient?.name ?? "None"}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.local_shipping,
                              size: 18,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Carrier: ${provider.selectedCarrier?.name ?? "None"} (${provider.distanceKm.toStringAsFixed(1)} km)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.shopping_bag,
                              size: 18,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Items: ${provider.selectedItems.length} products',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Financial Summary
                Card(
                  color: Colors.grey[50],
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey[300]!),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Financial Breakdown',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Items Gross Total:'),
                            Text(
                              'R\$ ${provider.grossTotal.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Items Net Total:'),
                            Text(
                              'R\$ ${provider.itemsNetTotal.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Shipping Cost:'),
                            Text(
                              'R\$ ${provider.shippingCost.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                        if (provider.paymentMethod ==
                            PaymentMethod.creditCard) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Credit Card Surcharge (4%):'),
                              Text(
                                'R\$ ${provider.creditCardSurcharge.toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                        ],
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Final Order Total:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'R\$ ${provider.finalOrderTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Payment Method & Installments
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Payment Method & Installments',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<PaymentMethod>(
                          value: provider.paymentMethod,
                          decoration: const InputDecoration(
                            labelText: 'Payment Method',
                            border: OutlineInputBorder(),
                          ),
                          items: PaymentMethod.values.map((method) {
                            var label = method.name;
                            if (method == PaymentMethod.creditCard)
                              label = 'Credit Card';
                            if (method == PaymentMethod.cash) label = 'Cash';
                            if (method == PaymentMethod.bankTransfer)
                              label = 'Bank Transfer (TED/DOC)';
                            if (method == PaymentMethod.pix) label = 'PIX';
                            return DropdownMenuItem(
                              value: method,
                              child: Text(label),
                            );
                          }).toList(),
                          onChanged: (method) {
                            if (method != null) {
                              provider.setPaymentMethod(method);
                            }
                          },
                        ),
                        if (provider.paymentMethod ==
                            PaymentMethod.creditCard) ...[
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            value: provider.installments,
                            decoration: const InputDecoration(
                              labelText: 'Installments (4% surcharge applies)',
                              border: OutlineInputBorder(),
                            ),
                            items: List.generate(18, (index) => index + 1).map((
                              count,
                            ) {
                              final allowed = provider.orderUseCase
                                  .validateInstallments(
                                    paymentMethod: provider.paymentMethod,
                                    installments: count,
                                    orderSubtotal: provider.itemsNetTotal,
                                  );
                              return DropdownMenuItem<int>(
                                value: count,
                                enabled: allowed,
                                child: Text(
                                  '$count installments${allowed ? '' : ' (Min amount not met)'}',
                                  style: TextStyle(
                                    color: allowed ? Colors.black : Colors.grey,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                provider.setInstallments(val);
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Delivery Date & Notes
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Delivery Date & Notes',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _deliveryDateController,
                          decoration: const InputDecoration(
                            labelText: 'Delivery Date (YYYY-MM-DD)',
                            border: OutlineInputBorder(),
                            hintText: 'e.g., 2025-12-31',
                          ),
                          onChanged: (val) => provider.setDeliveryDate(val),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _orderNotesController,
                          decoration: const InputDecoration(
                            labelText: 'Internal Order Notes (Never in PDF)',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                          onChanged: (val) => provider.setOrderNotes(val),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _paymentNotesController,
                          maxLength: 90,
                          decoration: const InputDecoration(
                            labelText:
                                'Payment Notes (Max 90 chars, appears in PDF)',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                          onChanged: (val) {
                            provider.setPaymentNotes(val);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // // Google Maps Location
                // ElevatedButton.icon(
                //   style: ElevatedButton.styleFrom(
                //     padding: const EdgeInsets.symmetric(vertical: 14),
                //   ),
                //   onPressed: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         builder: (_) => OrderMapPage(
                //           initialLocation: provider.clientCoordinates ?? provider.storeCoordinates,
                //         ),
                //       ),
                //     );
                //   },
                //   icon: const Icon(Icons.map),
                //   label: const Text('View Delivery Location Map (Google Maps)'),
                // ),
                // const SizedBox(height: 16),

                // Save / Finalize Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  onPressed: provider.isSaving
                      ? null
                      : () => _saveOrder(context),
                  child: provider.isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Finalize & Save Order',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

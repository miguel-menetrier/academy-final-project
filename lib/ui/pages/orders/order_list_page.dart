import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import 'providers/orders_provider.dart';

/// Screen listing recorded sales orders with pull-to-refresh, retry on error,
/// and navigation to order creation or order details.
class OrdersListPage extends StatefulWidget {
  /// Creates an [OrdersListPage].
  const OrdersListPage({super.key});

  @override
  State<OrdersListPage> createState() => _OrdersListPageState();
}

class _OrdersListPageState extends State<OrdersListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrdersProvider>().loadOrders();
    });
  }

  Future<void> _openOrderDetail({int? orderId}) async {
    final provider = context.read<OrdersProvider>();
    await Navigator.pushNamed(
      context,
      '/order-detail',
      arguments: orderId,
    );
    if (!mounted) return;
    await provider.loadOrders();
  }

  String _formatDeliveryDate(AppLocalizations loc, String? deliveryDate) {
    final trimmed = deliveryDate?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : loc.deliveryDateNotSet;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.ordersListTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<OrdersProvider>().loadOrders(),
          ),
        ],
      ),
      body: Consumer<OrdersProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    const SizedBox(height: 12),

                  ],
                ),
              ),
            );
          }

          if (provider.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    loc.noOrdersFound,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _openOrderDetail,
                    icon: const Icon(Icons.add),
                    label: Text(loc.createOrderButton),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadOrders,
            child: ListView.builder(
              itemCount: provider.orders.length,
              padding: const EdgeInsets.all(12.0),
              itemBuilder: (context, index) {
                final order = provider.orders[index];
                final deliveryDateText = _formatDeliveryDate(
                  loc,
                  order.deliveryDate,
                );

                return Card(
                  elevation: 1,
                  margin: const EdgeInsets.symmetric(vertical: 6.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.orderIdentifierLabel(order.identifier.toString()),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'R\$ ${order.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          loc.orderClientLabel(
                            provider.clientName(order.clientId),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(loc.orderDeliveryDateLabel(deliveryDateText)),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openOrderDetail(orderId: order.id),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openOrderDetail,
        child: const Icon(Icons.add),
      ),
    );
  }
}
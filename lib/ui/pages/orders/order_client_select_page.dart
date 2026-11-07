import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'order_product_select_page.dart';
import 'providers/order_detail_provider.dart';

class OrderSelectClientPage extends StatefulWidget {
  const OrderSelectClientPage({super.key});

  @override
  State<OrderSelectClientPage> createState() => _OrderSelectClientPageState();
}

class _OrderSelectClientPageState extends State<OrderSelectClientPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderDetailProvider>().loadFormData();
    });
  }

  void _showConfirmationDialog(
    BuildContext context,
    OrderDetailProvider provider,
    dynamic client,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Customer'),
        content: Text('Do you want to select "${client.name}" for this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Close dialog
              provider.setSelectedClient(client);

              // Navigate to the next page (Product Selection)
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: provider,
                    child: const OrderSelectProductsPage(),
                  ),
                ),
              );
            },
            child: const Text('Confirm & Proceed'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Order - Step 1: Customer')),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.clients.isEmpty) {
            return const Center(
              child: Text(
                'No customers found. Please add a customer first.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: provider.clients.length,
            itemBuilder: (context, index) {
              final client = provider.clients[index];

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
                  title: Text(
                    client.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('CNPJ: ${client.cnpj}'),
                      if (client.city != null && client.city!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text('City: ${client.city}'),
                      ],
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      _showConfirmationDialog(context, provider, client),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

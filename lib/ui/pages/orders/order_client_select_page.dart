import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/client.dart';
import '../../../../l10n/app_localizations.dart';
import 'order_product_select_page.dart';
import 'providers/order_detail_provider.dart';

/// Step in the order flow where the user selects a [Client] before choosing
/// products.
class OrderSelectClientPage extends StatefulWidget {
  /// Creates an [OrderSelectClientPage].
  const OrderSelectClientPage({super.key});

  @override
  State<OrderSelectClientPage> createState() => _OrderSelectClientPageState();
}

class _OrderSelectClientPageState extends State<OrderSelectClientPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrderDetailProvider>().loadFormData();
    });
  }

  void _navigateToProductSelect(
      BuildContext context,
      OrderDetailProvider provider,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const OrderSelectProductsPage(),
        ),
      ),
    );
  }

  Future<void> _showConfirmationDialog(
      BuildContext context,
      OrderDetailProvider provider,
      Client client,
      ) async {
    final loc = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.confirmCustomerTitle),
        content: Text(loc.confirmCustomerMessage(client.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(loc.cancelAction),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(loc.confirmAndProceedAction),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      provider.setSelectedClient(client);
      _navigateToProductSelect(context, provider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(loc.orderSelectClientTitle)),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.clients.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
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

          if (provider.clients.isEmpty) {
            return Center(
              child: Text(
                loc.noCustomersFoundMessage,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadFormData,
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: provider.clients.length,
              itemBuilder: (context, index) {
                final client = provider.clients[index];
                final city = client.city?.trim();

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
                        Text(loc.customerCnpjLabel(client.cnpj)),
                        if (city != null && city.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(loc.customerCityLabel(city)),
                        ],
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        _showConfirmationDialog(context, provider, client),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
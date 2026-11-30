import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import 'provider/carriers_provider.dart';

/// Screen displaying all active carriers with navigation to create or inspect
/// individual carrier records.
class CarriersListPage extends StatefulWidget {
  /// Creates a [CarriersListPage].
  const CarriersListPage({super.key});

  @override
  State<CarriersListPage> createState() => _CarriersListPageState();
}

class _CarriersListPageState extends State<CarriersListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CarriersProvider>().loadCarriers();
    });
  }

  Future<void> _openCarrierDetail({int? carrierId}) async {
    final provider = context.read<CarriersProvider>();
    await Navigator.pushNamed(
      context,
      '/carrier-detail',
      arguments: carrierId,
    );
    if (!mounted) return;
    await provider.loadCarriers();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.carriersListTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CarriersProvider>().loadCarriers(),
          ),
        ],
      ),
      body: Consumer<CarriersProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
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

          if (provider.carriers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    loc.noCarriersFound,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _openCarrierDetail,
                    icon: const Icon(Icons.add),
                    label: Text(loc.addCarrierButton),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadCarriers,
            child: ListView.builder(
              itemCount: provider.carriers.length,
              padding: const EdgeInsets.all(12.0),
              itemBuilder: (context, index) {
                final carrier = provider.carriers[index];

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
                      carrier.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(loc.carrierCnpjLabel(carrier.cnpj)),
                        const SizedBox(height: 2),
                        Text(
                          loc.carrierRatesLabel(
                            carrier.costPerKm.toStringAsFixed(2),
                            carrier.minimumPrice.toStringAsFixed(2),
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openCarrierDetail(carrierId: carrier.id),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCarrierDetail,
        child: const Icon(Icons.add),
      ),
    );
  }
}
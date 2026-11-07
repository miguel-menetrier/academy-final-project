import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'provider/carriers_provider.dart';

class CarriersListPage extends StatefulWidget {
  const CarriersListPage({super.key});

  @override
  State<CarriersListPage> createState() => _CarriersListPageState();
}

class _CarriersListPageState extends State<CarriersListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarriersProvider>().loadCarriers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carriers'),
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
                child: Text(
                  provider.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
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
                  const Text(
                    'No carriers found.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/carrier-detail').then((_) {
                        provider.loadCarriers();
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Carrier'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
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
                      Text('CNPJ: ${carrier.cnpj}'),
                      const SizedBox(height: 2),
                      Text(
                        'Cost/km: R\$ ${carrier.costPerKm.toStringAsFixed(2)} | Min Price: R\$ ${carrier.minimumPrice.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/carrier-detail',
                      arguments: carrier.id,
                    ).then((_) {
                      provider.loadCarriers();
                    });
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/carrier-detail').then((_) {
            context.read<CarriersProvider>().loadCarriers();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

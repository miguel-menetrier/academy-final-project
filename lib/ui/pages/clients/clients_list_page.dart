import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'provider/clients_provider.dart';

class ClientsListPage extends StatefulWidget {
  const ClientsListPage({super.key});

  @override
  State<ClientsListPage> createState() => _ClientsListPageState();
}

class _ClientsListPageState extends State<ClientsListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientsProvider>().loadClients();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ClientsProvider>().loadClients(),
          ),
        ],
      ),
      body: Consumer<ClientsProvider>(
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

          if (provider.clients.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No clients found.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to client detail/form page for creation
                      Navigator.pushNamed(context, '/client-detail').then((_) {
                        provider.loadClients();
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Client'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.clients.length,
            padding: const EdgeInsets.all(12.0),
            itemBuilder: (context, index) {
              final client = provider.clients[index];
              final locationText = [
                if (client.city != null && client.city!.isNotEmpty) client.city,
                if (client.state != null && client.state!.isNotEmpty)
                  client.state,
              ].join(', ');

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
                      if (locationText.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text('Location: $locationText'),
                      ],
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Navigate to detail page, passing client id or object
                    Navigator.pushNamed(
                      context,
                      '/client-detail',
                      arguments: client.id,
                    ).then((_) {
                      provider.loadClients();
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
          Navigator.pushNamed(context, '/client-detail').then((_) {
            context.read<ClientsProvider>().loadClients();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

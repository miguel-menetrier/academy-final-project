import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import 'provider/clients_provider.dart';

/// Screen displaying all active clients with navigation to create or inspect
/// individual client records.
class ClientsListPage extends StatefulWidget {
  /// Creates a [ClientsListPage].
  const ClientsListPage({super.key});

  @override
  State<ClientsListPage> createState() => _ClientsListPageState();
}

class _ClientsListPageState extends State<ClientsListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ClientsProvider>().loadClients();
    });
  }

  Future<void> _openClientDetail({int? clientId}) async {
    final provider = context.read<ClientsProvider>();
    await Navigator.pushNamed(
      context,
      '/client-detail',
      arguments: clientId,
    );
    if (!mounted) return;
    await provider.loadClients();
  }

  String _formatLocation(String? city, String? state) {
    final parts = <String>[
      if (city != null && city.trim().isNotEmpty) city.trim(),
      if (state != null && state.trim().isNotEmpty) state.trim(),
    ];
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.clientsListTitle),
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    loc.noClientsFound,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _openClientDetail,
                    icon: const Icon(Icons.add),
                    label: Text(loc.addClientButton),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadClients,
            child: ListView.builder(
              itemCount: provider.clients.length,
              padding: const EdgeInsets.all(12.0),
              itemBuilder: (context, index) {
                final client = provider.clients[index];
                final locationText = _formatLocation(client.city, client.state);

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
                        Text(loc.clientCnpjLabel(client.cnpj)),
                        if (locationText.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(loc.clientLocationLabel(locationText)),
                        ],
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openClientDetail(clientId: client.id),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openClientDetail,
        child: const Icon(Icons.add),
      ),
    );
  }
}
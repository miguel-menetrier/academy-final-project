import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../modules/settings/app_settings/app_settings_controller.dart';
import '../../../ui/routes/routes.dart'; // Ensure this matches your routes import

class HomePage extends StatelessWidget {
  final SettingsController controller;

  const HomePage({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.homeTitle),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.appSettings),
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          children: [
            _buildMenuCard(
              context,
              title: 'Store Settings',
              icon: Icons.store,
              routeName: AppRoutes.storeSettings,
            ),
            _buildMenuCard(
              context,
              title: 'Products',
              icon: Icons.inventory_2,
              routeName: AppRoutes
                  .productsListPage, // Update with your actual route constant if defined
            ),
            _buildMenuCard(
              context,
              title: 'Clients',
              icon: Icons.people,
              routeName: AppRoutes
                  .clientsListPage, // Update with your actual route constant if defined
            ),
            _buildMenuCard(
              context,
              title: 'Carriers',
              icon: Icons.local_shipping,
              routeName: AppRoutes
                  .carriersListPage, // Update with your actual route constant if defined
            ),
            _buildMenuCard(
              context,
              title: 'Orders',
              icon: Icons.shopping_cart,
              routeName: AppRoutes
                  .ordersListPage, // Update with your actual route constant if defined
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String routeName,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, routeName),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Theme.of(context).primaryColor),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

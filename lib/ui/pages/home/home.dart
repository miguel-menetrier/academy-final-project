import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../modules/settings/app_settings/app_settings_controller.dart';
import '../../../ui/routes/routes.dart';

/// Main hub screen providing localized navigation to store configuration and
/// core sales management modules.
class HomePage extends StatelessWidget {
  /// Application settings controller passed to the home screen.
  final SettingsController controller;

  /// Creates a [HomePage] with the given settings [controller].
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
            tooltip: loc.settingsTooltip,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _MenuNavigationTile(
              title: loc.storeSettingsMenu,
              icon: Icons.store_rounded,
              routeName: AppRoutes.storeSettings,
            ),
            _MenuNavigationTile(
              title: loc.productsMenu,
              icon: Icons.inventory_2_rounded,
              routeName: AppRoutes.productsListPage,
            ),
            _MenuNavigationTile(
              title: loc.clientsMenu,
              icon: Icons.people_rounded,
              routeName: AppRoutes.clientsListPage,
            ),
            _MenuNavigationTile(
              title: loc.carriersMenu,
              icon: Icons.local_shipping_rounded,
              routeName: AppRoutes.carriersListPage,
            ),
            _MenuNavigationTile(
              title: loc.ordersMenu,
              icon: Icons.shopping_cart_rounded,
              routeName: AppRoutes.ordersListPage,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuNavigationTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final String routeName;

  const _MenuNavigationTile({
    required this.title,
    required this.icon,
    required this.routeName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, routeName),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 28,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
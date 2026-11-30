import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../entities/carrier.dart';
import '../../../../l10n/app_localizations.dart';
import 'order_payment_select_page.dart';
import 'providers/order_detail_provider.dart';

/// Step in the order flow where the user views route metrics on a map and
/// selects a shipping [Carrier].
class OrderCarrierSelectPage extends StatefulWidget {
  /// Creates an [OrderCarrierSelectPage].
  const OrderCarrierSelectPage({super.key});

  @override
  State<OrderCarrierSelectPage> createState() => _OrderCarrierSelectPageState();
}

class _OrderCarrierSelectPageState extends State<OrderCarrierSelectPage> {
  static const LatLng _defaultPosition = LatLng(-27.2833, -48.9500);

  void _navigateToPayment(
      BuildContext context,
      OrderDetailProvider provider,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const OrderPaymentSelectPage(),
        ),
      ),
    );
  }

  Future<void> _showConfirmationDialog(
      BuildContext context,
      OrderDetailProvider provider,
      Carrier carrier,
      ) async {
    final loc = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.confirmCarrierTitle),
        content: Text(loc.confirmCarrierMessage(carrier.name)),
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
      provider.setSelectedCarrier(carrier);
      _navigateToPayment(context, provider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(loc.orderCarrierSelectTitle)),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.carriers.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  loc.noCarriersAvailableMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }

          final targetPosition =
              provider.clientCoordinates ??
                  provider.storeCoordinates ??
                  _defaultPosition;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                color: colorScheme.primaryContainer,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    provider.isLoadingRoute
                        ? Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          loc.calculatingRouteLabel,
                          style: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    )
                        : Text(
                      loc.deliveryDistanceLabel(
                        provider.distanceKm.toStringAsFixed(1),
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    if (provider.selectedCarrier != null &&
                        !provider.isLoadingRoute)
                      Text(
                        loc.shippingCostLabel(
                          provider.shippingCost.toStringAsFixed(2),
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                height: 180,
                margin: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: targetPosition,
                    zoom: 13.0,
                  ),
                  markers: {
                    if (provider.storeCoordinates != null)
                      Marker(
                        markerId: const MarkerId('store'),
                        position: provider.storeCoordinates!,
                        infoWindow: InfoWindow(
                          title: loc.storeLocationMarkerTitle,
                        ),
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueBlue,
                        ),
                      ),
                    if (provider.clientCoordinates != null)
                      Marker(
                        markerId: const MarkerId('client'),
                        position: provider.clientCoordinates!,
                        infoWindow: InfoWindow(
                          title: loc.customerDeliveryLocationMarkerTitle,
                        ),
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueRed,
                        ),
                      ),
                  },
                  polylines: {
                    if (provider.routePoints.isNotEmpty)
                      Polyline(
                        polylineId: const PolylineId('delivery_route'),
                        points: provider.routePoints,
                        color: colorScheme.primary,
                        width: 5,
                      ),
                  },
                  zoomControlsEnabled: true,
                  myLocationButtonEnabled: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 4.0,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.local_shipping,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      loc.selectCarrierHeader,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.carriers.length,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 4.0,
                  ),
                  itemBuilder: (context, index) {
                    final carrier = provider.carriers[index];
                    final isSelected =
                        provider.selectedCarrier?.id == carrier.id;

                    final estShipping = provider.orderUseCase
                        .calculateShippingCost(
                      distance: provider.distanceKm,
                      costPerKm: carrier.costPerKm,
                      minShippingCost: carrier.minimumPrice,
                    );

                    return Card(
                      elevation: isSelected ? 3 : 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? colorScheme.primary
                              : Colors.transparent,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 4.0),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 6.0,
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
                            const SizedBox(height: 2),
                            Text(loc.carrierCnpjLabel(carrier.cnpj)),
                            Text(
                              loc.carrierCostAndMinLabel(
                                carrier.costPerKm.toStringAsFixed(2),
                                carrier.minimumPrice.toStringAsFixed(2),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              loc.estimatedShippingLabel(
                                estShipping.toStringAsFixed(2),
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.tertiary,
                              ),
                            ),
                          ],
                        ),
                        trailing: Icon(
                          isSelected ? Icons.check_circle : Icons.chevron_right,
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        onTap: () {
                          provider.setSelectedCarrier(carrier);
                          _showConfirmationDialog(context, provider, carrier);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          return Container(
            padding: const EdgeInsets.all(16.0),
            color: colorScheme.surface,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: provider.selectedCarrier == null
                  ? null
                  : () => _navigateToPayment(context, provider),
              child: Text(
                loc.proceedToPaymentAndSummaryButton,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          );
        },
      ),
    );
  }
}
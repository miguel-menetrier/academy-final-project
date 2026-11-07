import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import 'order_payment_select_page.dart';
import 'providers/order_detail_provider.dart';

class OrderCarrierSelectPage extends StatefulWidget {
  const OrderCarrierSelectPage({super.key});

  @override
  State<OrderCarrierSelectPage> createState() => _OrderCarrierSelectPageState();
}

class _OrderCarrierSelectPageState extends State<OrderCarrierSelectPage> {
  void _showConfirmationDialog(
    BuildContext context,
    OrderDetailProvider provider,
    dynamic carrier,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Carrier'),
        content: Text(
          'Do you want to select "${carrier.name}" for this order delivery?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              provider.setSelectedCarrier(carrier);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: provider,
                    child: const OrderPaymentSelectPage(),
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
    final defaultPosition = const LatLng(-27.2833, -48.9500);

    return Scaffold(
      appBar: AppBar(title: const Text('New Order - Step 3: Carrier')),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.carriers.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No carriers available. Please register a carrier first in the Carriers module.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            );
          }

          final targetPosition =
              provider.clientCoordinates ??
              provider.storeCoordinates ??
              defaultPosition;

          return Column(
            children: [
              // Delivery Info Bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                color: Colors.blue[50],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery Distance: ${provider.distanceKm.toStringAsFixed(1)} km',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (provider.selectedCarrier != null)
                      Text(
                        'Shipping: R\$ ${provider.shippingCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                  ],
                ),
              ),

              // Embedded Google Map View
              Container(
                height: 180,
                margin: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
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
                        infoWindow: const InfoWindow(title: 'Store Location'),
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueBlue,
                        ),
                      ),
                    if (provider.clientCoordinates != null)
                      Marker(
                        markerId: const MarkerId('client'),
                        position: provider.clientCoordinates!,
                        infoWindow: const InfoWindow(
                          title: 'Customer Delivery Location',
                        ),
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueRed,
                        ),
                      ),
                  },
                  zoomControlsEnabled: true,
                  myLocationButtonEnabled: false,
                ),
              ),

              // Carrier Selection Header
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: Row(
                  children: [
                    Icon(Icons.local_shipping, size: 18, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'Select a Carrier for Shipping:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),

              // Carriers List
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
                          color: isSelected ? Colors.blue : Colors.transparent,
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
                            Text('CNPJ: ${carrier.cnpj}'),
                            Text(
                              'Cost per km: R\$ ${carrier.costPerKm.toStringAsFixed(2)} | Min: R\$ ${carrier.minimumPrice.toStringAsFixed(2)}',
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Estimated Shipping: R\$ ${estShipping.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        trailing: Icon(
                          isSelected ? Icons.check_circle : Icons.chevron_right,
                          color: isSelected ? Colors.blue : Colors.grey,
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
            color: Colors.white,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: provider.selectedCarrier == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: provider,
                            child: const OrderPaymentSelectPage(),
                          ),
                        ),
                      );
                    },
              child: const Text(
                'Proceed to Payment & Summary',
                style: TextStyle(fontSize: 16),
              ),
            ),
          );
        },
      ),
    );
  }
}

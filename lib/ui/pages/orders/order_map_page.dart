// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// class OrderMapPage extends StatelessWidget {
//   final LatLng? initialLocation;
//
//   const OrderMapPage({super.key, this.initialLocation});
//
//   @override
//   Widget build(BuildContext context) {
//     // Default location (e.g. Gaspar, SC or center of operations)
//     final defaultPosition = initialLocation ?? const LatLng(-27.2833, -48.9500);
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Delivery Location Map')),
//       body: GoogleMap(
//         initialCameraPosition: CameraPosition(
//           target: defaultPosition,
//           zoom: 14.0,
//         ),
//         markers: {
//           Marker(
//             markerId: const MarkerId('store_location'),
//             position: defaultPosition,
//             infoWindow: const InfoWindow(title: 'Store / Delivery Location'),
//           ),
//         },
//         myLocationButtonEnabled: true,
//         zoomControlsEnabled: true,
//       ),
//     );
//   }
// }

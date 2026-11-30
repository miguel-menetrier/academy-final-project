import '../../entities/delivery_route.dart';

/// Contract for resolving driving routes as [DeliveryRoute] records.
abstract class DirectionsRepository {
  /// Calculates a driving route from the origin coordinates to the
  /// destination coordinates.
  Future<DeliveryRoute> getDrivingRoute({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
  });
}
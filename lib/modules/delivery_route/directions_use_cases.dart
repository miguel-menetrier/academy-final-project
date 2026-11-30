import '../../entities/delivery_route.dart';
import 'delivery_route_repository.dart';

/// Use case for fetching a driving [DeliveryRoute] between two coordinates.
class GetDrivingRoute {
  /// Repository used to resolve driving routes.
  final DirectionsRepository repository;

  /// Creates a [GetDrivingRoute] use case backed by [repository].
  GetDrivingRoute(this.repository);

  /// Computes a driving route from the origin coordinates to the destination
  /// coordinates.
  Future<DeliveryRoute> call({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
  }) {
    return repository.getDrivingRoute(
      originLatitude: originLatitude,
      originLongitude: originLongitude,
      destinationLatitude: destinationLatitude,
      destinationLongitude: destinationLongitude,
    );
  }
}
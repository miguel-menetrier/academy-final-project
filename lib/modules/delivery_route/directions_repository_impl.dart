import '../../database/directions_datasource.dart';
import '../../entities/delivery_route.dart';
import 'delivery_route_repository.dart';

/// Repository implementation that delegates driving route lookups to
/// [GoogleDirectionsService].
class DirectionsRepositoryImpl implements DirectionsRepository {
  /// External directions service used to compute driving routes.
  final GoogleDirectionsService service;

  /// Creates a [DirectionsRepositoryImpl] with the given [service].
  DirectionsRepositoryImpl({required this.service});

  @override
  Future<DeliveryRoute> getDrivingRoute({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
  }) {
    return service.getDrivingRoute(
      originLatitude: originLatitude,
      originLongitude: originLongitude,
      destinationLatitude: destinationLatitude,
      destinationLongitude: destinationLongitude,
    );
  }
}
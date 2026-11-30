/// Geographic coordinate point along a delivery route.
class RoutePoint {
  /// Latitude in decimal degrees.
  final double latitude;

  /// Longitude in decimal degrees.
  final double longitude;

  /// Creates a [RoutePoint] with the given coordinates.
  const RoutePoint({required this.latitude, required this.longitude});
}

/// Calculated route metadata and polyline points for a delivery.
class DeliveryRoute {
  /// Total route distance in meters.
  final double distanceMeters;

  /// Estimated travel duration in seconds.
  final int durationSeconds;

  /// Ordered list of coordinates forming the route path.
  final List<RoutePoint> points;

  /// Creates a [DeliveryRoute] instance.
  const DeliveryRoute({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.points,
  });

  /// Total route distance converted to kilometers.
  double get distanceKm => distanceMeters / 1000;
}
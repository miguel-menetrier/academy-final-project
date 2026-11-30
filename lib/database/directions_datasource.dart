import 'dart:convert';

import 'package:http/http.dart' as http;

import '../entities/delivery_route.dart';

/// Service for computing driving routes via the Google Routes API.
class GoogleDirectionsService {
  /// API key used to authenticate Google Routes requests.
  final String apiKey;

  /// HTTP client used to send route calculation requests.
  final http.Client client;

  /// Creates a [GoogleDirectionsService] with the given [apiKey] and [client].
  GoogleDirectionsService({required this.apiKey, required this.client});

  /// Fetches a driving [DeliveryRoute] between the origin and destination
  /// coordinates.
  Future<DeliveryRoute> getDrivingRoute({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
  }) async {
    if (apiKey.isEmpty) {
      throw Exception('GOOGLE_ROUTES_API_KEY não foi definida');
    }

    final requestBody = {
      'origin': {
        'location': {
          'latLng': {'latitude': originLatitude, 'longitude': originLongitude},
        },
      },
      'destination': {
        'location': {
          'latLng': {
            'latitude': destinationLatitude,
            'longitude': destinationLongitude,
          },
        },
      },
      'travelMode': 'DRIVE',
    };

    try {
      final response = await client.post(
        Uri.https('routes.googleapis.com', '/directions/v2:computeRoutes'),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': apiKey,
          'X-Goog-FieldMask':
          'routes.distanceMeters,routes.polyline.encodedPolyline',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode != 200) {
        throw Exception('Routes HTTP ${response.statusCode}: ${response.body}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = data['routes'] as List<dynamic>?;

      if (routes == null || routes.isEmpty) {
        throw Exception('Nenhuma rota encontrada');
      }

      final route = routes.first as Map<String, dynamic>;
      final distanceMeters =
          (route['distanceMeters'] as num?)?.toDouble() ?? 0.0;

      final polylineData = route['polyline'] as Map<String, dynamic>?;
      final encodedPolyline = polylineData?['encodedPolyline'] as String?;

      if (encodedPolyline == null || encodedPolyline.isEmpty) {
        throw Exception('Polyline da rota vazia ou inválida');
      }

      return DeliveryRoute(
        distanceMeters: distanceMeters,
        durationSeconds: 0,
        points: _decodePolyline(encodedPolyline),
      );
    } catch (e) {
      rethrow;
    }
  }

  List<RoutePoint> _decodePolyline(String encoded) {
    final points = <RoutePoint>[];
    var index = 0;
    var latitude = 0;
    var longitude = 0;

    while (index < encoded.length) {
      var result = 0;
      var shift = 0;
      int byte;

      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1f) << shift;
        shift += 5;
      } while (byte >= 0x20);

      final deltaLatitude = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);

      latitude += deltaLatitude;

      result = 0;
      shift = 0;

      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1f) << shift;
        shift += 5;
      } while (byte >= 0x20);

      final deltaLongitude = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);

      longitude += deltaLongitude;

      points.add(
        RoutePoint(latitude: latitude / 1e5, longitude: longitude / 1e5),
      );
    }

    return points;
  }
}
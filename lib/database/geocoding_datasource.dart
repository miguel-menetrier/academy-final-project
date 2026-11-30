import 'package:geocoding/geocoding.dart';

/// Data source for resolving addresses into geographic coordinates.
class GeocodingPackageDataSource {
  /// Converts address components into a map containing `'latitude'` and
  /// `'longitude'` values.
  Future<Map<String, double>> getCoordinatesFromAddress({

    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  }) async {
    if ([
      street,
      number,
      city,
      state,
      cep,
    ].any((value) => value.trim().isEmpty)) {
      throw ArgumentError('All address fields are required.');
    }

    final address = '$street, $number, $city - $state, $cep, Brasil';

    try {
      final locations = await locationFromAddress(address);

      if (locations.isEmpty) {
        throw Exception('Address not found.');
      }

      final location = locations.first;

      return {'latitude': location.latitude, 'longitude': location.longitude};
    } catch (e) {
      throw Exception('Failed to get coordinates: $e');
    }
  }
}
/// Application use cases for converting street addresses into geographic
/// coordinates.
abstract class GeocodingUseCases {
  /// Resolves latitude and longitude coordinates for the given address fields.
  Future<Map<String, double>> getCoordinatesFromAddress({

    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  });
}

/// Contract for data sources or repositories resolving address geocoding.
abstract class GeocodingRepository {
  /// Fetches latitude and longitude coordinates for the given address fields.
  Future<Map<String, double>> getCoordinatesFromAddress({

    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  });
}
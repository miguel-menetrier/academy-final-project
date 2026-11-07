abstract class GeocodingUseCases {
  Future<Map<String, double>> getCoordinatesFromAddress({
    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  });
}

abstract class GeocodingRepository {
  Future<Map<String, double>> getCoordinatesFromAddress({
    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  });
}

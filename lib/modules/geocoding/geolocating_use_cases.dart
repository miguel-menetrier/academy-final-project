import 'geolocating_spec.dart';

/// Use case implementation for converting street addresses into coordinates.
class GeocodingUseCasesImpl implements GeocodingUseCases {
  /// Repository used to resolve address geocoding.
  final GeocodingRepository repository;

  /// Creates a [GeocodingUseCasesImpl] backed by [repository].
  GeocodingUseCasesImpl(this.repository);

  @override
  Future<Map<String, double>> getCoordinatesFromAddress({

    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  }) async {
    return await repository.getCoordinatesFromAddress(
      street: street,
      number: number,
      city: city,
      state: state,
      cep: cep,
    );
  }
}
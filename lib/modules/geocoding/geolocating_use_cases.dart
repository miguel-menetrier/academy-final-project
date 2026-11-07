import 'geolocating_spec.dart';

class GeocodignUseCasesImpl implements GeocodingUseCases {
  final GeocodingRepository repository;

  GeocodignUseCasesImpl(this.repository);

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

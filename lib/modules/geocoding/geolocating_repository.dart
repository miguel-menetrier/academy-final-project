import '../../database/geocoding_datasource.dart';
import 'geolocating_spec.dart';

class GeocodingRepositoryImpl implements GeocodingRepository {
  final GeocodingPackageDataSource geocodingPackageDataSource;

  GeocodingRepositoryImpl(this.geocodingPackageDataSource);

  @override
  Future<Map<String, double>> getCoordinatesFromAddress({
    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  }) async {
    return await geocodingPackageDataSource.getCoordinatesFromAddress(
      street: street,
      number: number,
      city: city,
      state: state,
      cep: cep,
    );
  }
}

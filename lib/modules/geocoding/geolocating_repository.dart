import '../../database/geocoding_datasource.dart';
import 'geolocating_spec.dart';

/// Repository implementation that delegates address geocoding to
/// [GeocodingPackageDataSource].
class GeocodingRepositoryImpl implements GeocodingRepository {
  /// Data source used to resolve street addresses into geographic coordinates.
  final GeocodingPackageDataSource geocodingPackageDataSource;

  /// Creates a [GeocodingRepositoryImpl] backed by [geocodingPackageDataSource]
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

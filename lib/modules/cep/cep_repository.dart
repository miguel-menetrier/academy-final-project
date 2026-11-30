import '../../database/cep_datasource.dart';
import 'cep_spec.dart';

/// Repository implementation for looking up addresses by CEP.
class CepRepositoryImpl implements CepRepository {
  /// Remote data source used to query CEP address details.
  final CepRemoteDataSource cepRemoteDataSource;

  /// Creates a [CepRepositoryImpl] backed by [cepRemoteDataSource].
  CepRepositoryImpl(this.cepRemoteDataSource);

  @override
  Future<Map<String, dynamic>> fetchAddressByCep(String cep) async {

    return await cepRemoteDataSource.fetchAddressByCep(cep);
  }
}
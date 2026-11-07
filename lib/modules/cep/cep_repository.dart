import '../../database/cep_datasource.dart';
import 'cep_spec.dart';

class CepRepositoryImpl implements CepRepository {
  CepRemoteDataSource cepRemoteDataSource;

  CepRepositoryImpl(this.cepRemoteDataSource);

  @override
  Future<Map<String, dynamic>> fetchAddressByCep(String cep) async {
    return await cepRemoteDataSource.fetchAddressByCep(cep);
  }
}

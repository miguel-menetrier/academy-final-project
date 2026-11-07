import '../../database/cnpj_datasource.dart';
import 'cnpj_spec.dart';

class CnpjRepositoryImpl implements CnpjRepository {
  final CnpjRemoteDataSource cnpjRemoteDataSource;

  CnpjRepositoryImpl(this.cnpjRemoteDataSource);

  @override
  Future<Map<String, dynamic>> fetchCompanyByCnpj(String cnpj) async {
    return await cnpjRemoteDataSource.fetchCompanyByCnpj(cnpj);
  }
}

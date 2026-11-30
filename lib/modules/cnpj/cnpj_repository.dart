import '../../database/cnpj_datasource.dart';
import 'cnpj_spec.dart';

/// Repository implementation for looking up company details by CNPJ.
class CnpjRepositoryImpl implements CnpjRepository {
  /// Remote data source used to query CNPJ company details.
  final CnpjRemoteDataSource cnpjRemoteDataSource;

  /// Creates a [CnpjRepositoryImpl] backed by [cnpjRemoteDataSource].
  CnpjRepositoryImpl(this.cnpjRemoteDataSource);

  @override
  Future<Map<String, dynamic>> fetchCompanyByCnpj(String cnpj) async {

    return await cnpjRemoteDataSource.fetchCompanyByCnpj(cnpj);
  }
}
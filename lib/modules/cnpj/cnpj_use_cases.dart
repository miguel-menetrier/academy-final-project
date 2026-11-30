import 'cnpj_spec.dart';

/// Use case implementation for looking up company details by CNPJ.
class CnpjUseCasesImpl implements CnpjUseCases {
  /// Repository used to resolve CNPJ lookups.
  final CnpjRepository repository;

  /// Creates a [CnpjUseCasesImpl] backed by [repository].
  CnpjUseCasesImpl(this.repository);

  @override
  Future<Map<String, dynamic>> fetchCompanyByCnpj(String cnpj) async {
    return await repository.fetchCompanyByCnpj(cnpj);
  }
}
/// Contract for data sources or repositories resolving CNPJ lookups.
abstract class CnpjRepository {
  /// Retrieves company details for the given [cnpj].
  Future<Map<String, dynamic>> fetchCompanyByCnpj(String cnpj);
}

/// Application use cases for looking up Brazilian company data by CNPJ.
abstract class CnpjUseCases {
  /// Fetches company details for the given [cnpj].
  Future<Map<String, dynamic>> fetchCompanyByCnpj(String cnpj);
}
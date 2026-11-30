/// Application use cases for looking up Brazilian postal code (CEP) data.
abstract class CepUseCases {
  /// Fetches address details for the given [cep].
  Future<Map<String, dynamic>> fetchAddressByCep(String cep);

}

/// Contract for data sources or repositories resolving CEP lookups.
abstract class CepRepository {
  /// Retrieves address data for the given [cep].
  Future<Map<String, dynamic>> fetchAddressByCep(String cep);

}
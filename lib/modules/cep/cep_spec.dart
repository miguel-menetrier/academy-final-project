abstract class CepUseCases {
  Future<Map<String, dynamic>> fetchAddressByCep(String cep);
}

abstract class CepRepository {
  Future<Map<String, dynamic>> fetchAddressByCep(String cep);
}

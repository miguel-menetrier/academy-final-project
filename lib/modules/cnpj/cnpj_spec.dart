abstract class CnpjRepository {
  Future<void> fetchCompanyByCnpj(String cep);
}

abstract class CnpjUseCases {
  Future<void> fetchCompanyByCnpj(String cep);
}

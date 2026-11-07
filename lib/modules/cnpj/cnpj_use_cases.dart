import 'cnpj_spec.dart';

class CnpjUseCasesImpl implements CnpjUseCases {
  final CnpjRepository repository;

  CnpjUseCasesImpl(this.repository);

  @override
  Future<void> fetchCompanyByCnpj(String cep) async {
    return await repository.fetchCompanyByCnpj(cep);
  }
}

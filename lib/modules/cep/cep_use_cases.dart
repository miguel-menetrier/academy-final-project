import 'cep_spec.dart';

class CepUseCasesImpl implements CepUseCases {
  final CepRepository repository;

  CepUseCasesImpl(this.repository);

  @override
  Future<Map<String, dynamic>> fetchAddressByCep(String cep) async {
    return await repository.fetchAddressByCep(cep);
  }
}

import 'cep_spec.dart';

/// Use case implementation for looking up addresses by CEP.
class CepUseCasesImpl implements CepUseCases {
  /// Repository used to resolve CEP lookups.
  final CepRepository repository;

  /// Creates a [CepUseCasesImpl] backed by [repository].
  CepUseCasesImpl(this.repository);

  @override
  Future<Map<String, dynamic>> fetchAddressByCep(String cep) async {

    return await repository.fetchAddressByCep(cep);
  }
}
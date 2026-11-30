import '../../entities/client.dart';
import 'clients_spec.dart';

/// Use case implementation for validating and managing customer [Client] records.
class ClientsUseCasesImpl implements ClientsUseCases {
  /// Repository used to persist and query client records.
  final ClientsRepository repository;

  /// Creates a [ClientsUseCasesImpl] backed by [repository].
  ClientsUseCasesImpl(this.repository);

  @override
  Future<void> insertClient(Client client) async {
    await _validateClient(client);
    await repository.insertClient(client);
  }

  @override
  Future<void> updateClient(Client client) async {
    await _validateClient(client);
    await repository.updateClient(client);
  }

  @override
  Future<void> deleteClient(int id) async {
    await repository.deleteClient(id);
  }

  @override
  Future<Client> getClientById(int id) async {
    return await repository.getClientById(id);
  }

  @override
  Future<List<Client>> listClients() async {
    return await repository.listClients();
  }

  Future<void> _validateClient(Client client) async {
    if (client.name.trim().isEmpty) {
      throw ArgumentError('Client name cannot be empty.');
    }
    if (client.corporateName.trim().isEmpty) {
      throw ArgumentError('Corporate name cannot be empty.');
    }
    if (client.cnpj.trim().isEmpty || !_isValidCnpj(client.cnpj)) {
      throw ArgumentError('Invalid or empty CNPJ provided for the client.');
    }

    // Ensure duplicate CNPJs are blocked among active clients.
    final exists = await repository.cnpjExists(
      client.cnpj,
      excludeClientId: client.id,
    );
    if (exists) {
      throw ArgumentError('A client with this CNPJ is already registered.');
    }

    if (client.state != null && client.state!.trim().isEmpty) {
      throw ArgumentError('State cannot be empty.');
    }
    if (client.city != null && client.city!.trim().isEmpty) {
      throw ArgumentError('City cannot be empty.');
    }
    if (client.cep != null && client.cep!.trim().isEmpty) {
      throw ArgumentError('CEP cannot be empty.');
    }
    if (client.street != null && client.street!.trim().isEmpty) {
      throw ArgumentError('Street cannot be empty.');
    }
    if (client.number != null && client.number!.trim().isEmpty) {
      throw ArgumentError('Number cannot be empty.');
    }
    if (client.latitude.isNaN || client.latitude == 0.0) {
      throw ArgumentError('Invalid latitude coordinate.');
    }
    if (client.longitude.isNaN || client.longitude == 0.0) {
      throw ArgumentError('Invalid longitude coordinate.');
    }
  }

  bool _isValidCnpj(String cnpj) {
    final numbers = cnpj.replaceAll(RegExp(r'\D'), '');

    if (numbers.length != 14) return false;

    if (RegExp(r'^(\d)\1{13}$').hasMatch(numbers)) return false;

    final digits = numbers.split('').map(int.parse).toList();

    var sum = 0;
    var weight = 5;
    for (var i = 0; i < 12; i++) {
      sum += digits[i] * weight;
      weight = (weight == 2) ? 9 : weight - 1;
    }
    var digit1 = sum % 11;
    digit1 = (digit1 < 2) ? 0 : 11 - digit1;

    if (digits[12] != digit1) return false;

    sum = 0;
    weight = 6;
    for (var i = 0; i < 13; i++) {
      sum += digits[i] * weight;
      weight = (weight == 2) ? 9 : weight - 1;
    }
    var digit2 = sum % 11;
    digit2 = (digit2 < 2) ? 0 : 11 - digit2;

    if (digits[13] != digit2) return false;

    return true;
  }
}
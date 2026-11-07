import '../../entities/client.dart';

abstract class CLientsUseCases {
  Future<void> insertClient(Client client);

  Future<void> updateClient(Client client);

  Future<void> deleteClient(int id);

  Future<List<Client>> listClients();

  Future<Client> getClientById(int id);
}

abstract class ClientsRepository {
  Future<void> insertClient(Client client);

  Future<void> updateClient(Client client);

  Future<void> deleteClient(int id);

  Future<List<Client>> listClients();

  Future<Client> getClientById(int id);

  Future<bool> cnpjExists(String cnpj, {int? excludeClientId});
}

import '../../entities/client.dart';

/// Application use cases for managing customer [Client] records.
abstract class ClientsUseCases {
  /// Creates a new client.
  Future<void> insertClient(Client client);

  /// Updates an existing client.
  Future<void> updateClient(Client client);

  /// Deletes a client by [id].
  Future<void> deleteClient(int id);

  /// Lists active clients.
  Future<List<Client>> listClients();

  /// Fetches a client by [id].
  Future<Client> getClientById(int id);
}

/// Contract for persisting and querying customer [Client] records.
abstract class ClientsRepository {
  /// Inserts a new client record into storage.
  Future<void> insertClient(Client client);

  /// Updates an existing client record.
  Future<void> updateClient(Client client);

  /// Marks the client with the given [id] as deleted.
  Future<void> deleteClient(int id);

  /// Returns all active (non-deleted) clients.
  Future<List<Client>> listClients();

  /// Retrieves an active client by [id] or throws if not found.
  Future<Client> getClientById(int id);

  /// Checks whether a client with the given [cnpj] already exists among
  /// active records, optionally ignoring [excludeClientId].
  Future<bool> cnpjExists(String cnpj, {int? excludeClientId});
}
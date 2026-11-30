import '../../entities/carrier.dart';

/// Contract for persisting and querying shipping [Carrier] records.
abstract class CarriersRepository {
  /// Inserts a new carrier record into storage.
  Future<void> insertCarrier(Carrier carrier);

  /// Updates an existing carrier record.
  Future<void> updateCarrier(Carrier carrier);

  /// Marks the carrier with the given [id] as deleted.
  Future<void> deleteCarrier(int id);

  /// Retrieves an active carrier by [id] or throws if not found.
  Future<Carrier> getCarrierById(int id);

  /// Returns all active (non-deleted) carriers.
  Future<List<Carrier>> listCarriers();

  /// Checks whether a carrier with the given [cnpj] already exists among
  /// active records, optionally ignoring [excludeCarrierId].
  Future<bool> cnpjExists(String cnpj, {int? excludeCarrierId});
}

/// Application use cases for managing shipping carriers.
abstract class CarriersUseCases {
  /// Creates a new carrier.
  Future<void> insertCarrier(Carrier carrier);

  /// Updates an existing carrier.
  Future<void> updateCarrier(Carrier carrier);

  /// Deletes a carrier by [id].
  Future<void> deleteCarrier(int id);

  /// Fetches a carrier by [id].
  Future<Carrier> getCarrierById(int id);

  /// Lists available carriers.
  Future<List<Carrier>> listCarriers();
}
import '../../../entities/store_settings.dart';

/// Contract for persisting and retrieving the singleton [StoreSettings] record.
abstract class StoreSettingsRepository {
  /// Inserts or updates the [storeSettings] configuration record.
  Future<void> save(StoreSettings storeSettings);

  /// Loads the persisted [StoreSettings] record, or `null` if none exists yet.
  Future<StoreSettings?> loadStoreSettings();
}

/// Application use cases for managing [StoreSettings] configuration.
abstract class StoreSettingsUseCase {
  /// Validates and saves the [storeSettings] configuration record.
  Future<void> save(StoreSettings storeSettings);

  /// Loads the persisted [StoreSettings] record, or `null` if none exists yet.
  Future<StoreSettings?> loadStoreSettings();
}
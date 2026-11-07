import '../../../entities/store_settings.dart';

abstract class StoreSettingsRepository {
  Future<void> save(StoreSettings storeSettings);

  Future<StoreSettings?> loadStoreSettings();
}

abstract class StoreSettingsUseCase {
  Future<void> save(StoreSettings storeSettings);

  Future<StoreSettings?> loadStoreSettings();
}

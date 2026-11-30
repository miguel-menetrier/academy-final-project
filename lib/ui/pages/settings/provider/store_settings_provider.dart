
import 'package:flutter/foundation.dart';

import '../../../../entities/store_settings.dart';
import '../../../../modules/cep/cep_spec.dart';
import '../../../../modules/cnpj/cnpj_spec.dart';
import '../../../../modules/geocoding/geolocating_spec.dart';
import '../../../../modules/settings/store_settings/store_settings_spec.dart';

/// State provider responsible for managing store settings and external
/// lookups, including CNPJ, CEP, and address geocoding.
///
/// This provider manages:
/// - Loading and saving persisted store settings.
/// - Fetching company information using a CNPJ.
/// - Fetching address information using a CEP.
/// - Resolving geographic coordinates from address information.
/// - Tracking loading states and errors for asynchronous operations.
class StoreSettingsProvider extends ChangeNotifier {
  /// Use case responsible for loading and saving store settings.
  final StoreSettingsUseCase _storeSettingsUseCase;

  /// Use case responsible for retrieving address information by CEP.
  final CepUseCases _cepUseCases;

  /// Use case responsible for retrieving company information by CNPJ.
  final CnpjUseCases _cnpjUseCases;

  /// Use case responsible for resolving geographic coordinates.
  final GeocodingUseCases _geocodingUseCases;

  /// Creates a [StoreSettingsProvider] with all required use cases.
  ///
  /// All dependencies are injected to keep the provider independent of
  /// concrete data sources and repository implementations.
  StoreSettingsProvider({
    required this._storeSettingsUseCase,
    required this._cepUseCases,
    required this._cnpjUseCases,
    required this._geocodingUseCases,
  });

  /// Currently loaded or persisted store settings.
  ///
  /// Returns `null` if the settings have not been loaded yet.
  StoreSettings? _settings;

  /// Indicates whether store settings are currently being loaded or saved.
  bool _isLoading = false;

  /// Indicates whether a CNPJ lookup is currently in progress.
  bool _isFetchingCnpj = false;

  /// Indicates whether a CEP lookup is currently in progress.
  bool _isFetchingCep = false;

  /// Indicates whether address geocoding is currently in progress.
  bool _isFetchingCoordinates = false;

  /// Stores the latest error message from a failed operation.
  ///
  /// Returns `null` when no error has occurred or when the latest operation
  /// has cleared the previous error.
  String? _errorMessage;

  /// Returns the currently loaded store settings.
  StoreSettings? get settings => _settings;

  /// Returns whether store settings are currently loading or saving.
  bool get isLoading => _isLoading;

  /// Returns whether a CNPJ lookup is currently in progress.
  bool get isFetchingCnpj => _isFetchingCnpj;

  /// Returns whether a CEP lookup is currently in progress.
  bool get isFetchingCep => _isFetchingCep;

  /// Returns whether address geocoding is currently in progress.
  bool get isFetchingCoordinates => _isFetchingCoordinates;

  /// Returns the latest error message, if any.
  String? get errorMessage => _errorMessage;

  /// Executes an asynchronous lookup using shared loading and error handling.
  ///
  /// Sets the corresponding loading state to `true` before executing [action]
  /// and resets it to `false` when the operation finishes.
  ///
  /// Clears any previous error message before starting the operation.
  /// If [action] throws an exception, the error is stored using [errorPrefix]
  /// and `null` is returned.
  ///
  /// Parameters:
  /// - [action]: Asynchronous operation to execute.
  /// - [setBusy]: Callback used to update the operation's loading state.
  /// - [errorPrefix]: Description added before the caught exception.
  ///
  /// Returns the result of [action], or `null` if the operation fails.
  Future<T?> _runLookup<T>({
    required Future<T?> Function() action,
    required void Function({required bool isBusy}) setBusy,
    required String errorPrefix,
  }) async {
    setBusy(isBusy: true);
    _errorMessage = null;
    notifyListeners();

    try {
      return await action();
    } catch (e) {
      _errorMessage = '$errorPrefix: $e';
      return null;
    } finally {
      setBusy(isBusy: false);
      notifyListeners();
    }
  }

  /// Loads persisted store settings and updates the provider state.
  ///
  /// Sets [isLoading] to `true` while the operation is in progress.
  /// On success, updates [settings] with the loaded configuration.
  /// On failure, stores an error message in [errorMessage].
  ///
  /// Notifies listeners before and after the operation.
  Future<void> loadStoreSettings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _storeSettingsUseCase.loadStoreSettings();
    } catch (e) {
      _errorMessage = 'Failed to load store settings: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Saves the provided [storeSettings] and updates the cached provider state.
  ///
  /// Sets [isLoading] to `true` while the operation is in progress.
  /// On success, updates [settings] with the saved configuration.
  /// On failure, stores the exception message in [errorMessage].
  ///
  /// Returns:
  /// - `true` if the settings are successfully saved.
  /// - `false` if the operation fails.
  ///
  /// Notifies listeners before and after the operation.
  Future<bool> saveStoreSettings(
      StoreSettings storeSettings,
      ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _storeSettingsUseCase.save(storeSettings);
      _settings = storeSettings;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches company information associated with the provided [cnpj].
  ///
  /// Uses [CnpjUseCases] to retrieve company registration details.
  /// Updates [isFetchingCnpj] while the request is in progress.
  ///
  /// Returns:
  /// - A map containing the company information on success.
  /// - `null` if the lookup fails.
  ///
  /// Any exception is captured and stored in [errorMessage].
  Future<Map<String, dynamic>?> fetchCnpj(String cnpj) {
    return _runLookup<Map<String, dynamic>>(
      action: () => _cnpjUseCases.fetchCompanyByCnpj(cnpj),
      setBusy: ({required isBusy}) => _isFetchingCnpj = isBusy,
      errorPrefix: 'Failed to fetch CNPJ data',
    );
  }

  /// Fetches address information associated with the provided [cep].
  ///
  /// Uses [CepUseCases] to retrieve address details.
  /// Updates [isFetchingCep] while the request is in progress.
  ///
  /// Returns:
  /// - A map containing the address information on success.
  /// - `null` if the lookup fails.
  ///
  /// Any exception is captured and stored in [errorMessage].
  Future<Map<String, dynamic>?> fetchCep(String cep) {
    return _runLookup<Map<String, dynamic>>(
      action: () => _cepUseCases.fetchAddressByCep(cep),
      setBusy: ({required isBusy}) => _isFetchingCep = isBusy,
      errorPrefix: 'Failed to fetch CEP data',
    );
  }

  /// Resolves geographic coordinates from the provided address information.
  ///
  /// Uses [GeocodingUseCases] to retrieve the latitude and longitude
  /// associated with the specified address.
  ///
  /// Parameters:
  /// - [street]: Street or avenue name.
  /// - [number]: Building or property number.
  /// - [city]: City where the address is located.
  /// - [state]: State or region where the address is located.
  /// - [cep]: Brazilian postal code associated with the address.
  ///
  /// Updates [isFetchingCoordinates] while the request is in progress.
  ///
  /// Returns:
  /// - A map containing latitude and longitude on success.
  /// - `null` if the lookup fails.
  ///
  /// Any exception is captured and stored in [errorMessage].
  Future<Map<String, double>?> fetchCoordinates({
    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  }) {
    return _runLookup<Map<String, double>>(
      action: () => _geocodingUseCases.getCoordinatesFromAddress(
        street: street,
        number: number,
        city: city,
        state: state,
        cep: cep,
      ),
      setBusy: ({required isBusy}) => _isFetchingCoordinates = isBusy,
      errorPrefix: 'Failed to fetch coordinates',
    );
  }
}

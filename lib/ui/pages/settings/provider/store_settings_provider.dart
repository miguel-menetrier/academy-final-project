import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../entities/store_settings.dart';
import '../../../../modules/cep/cep_spec.dart';
import '../../../../modules/cnpj/cnpj_spec.dart';
import '../../../../modules/geocoding/geolocating_spec.dart';
import '../../../../modules/settings/store_settings/store_settings_spec.dart';

class StoreSettingsProvider extends ChangeNotifier {
  final StoreSettingsUseCase _storeSettingsUseCase;
  final CepUseCases _cepUseCases;
  final CnpjUseCases _cnpjUseCases;
  final GeocodingUseCases _geocodingUseCases;

  StoreSettingsProvider({
    required StoreSettingsUseCase storeSettingsUseCase,
    required CepUseCases cepUseCases,
    required CnpjUseCases cnpjUseCases,
    required GeocodingUseCases geocodingUseCases,
  }) : _storeSettingsUseCase = storeSettingsUseCase,
       _cepUseCases = cepUseCases,
       _cnpjUseCases = cnpjUseCases,
       _geocodingUseCases = geocodingUseCases;

  StoreSettings? _settings;
  bool _isLoading = false;
  bool _isFetchingCnpj = false;
  bool _isFetchingCep = false;
  bool _isFetchingCoordinates = false;
  String? _errorMessage;

  StoreSettings? get settings => _settings;

  bool get isLoading => _isLoading;

  bool get isFetchingCnpj => _isFetchingCnpj;

  bool get isFetchingCep => _isFetchingCep;

  bool get isFetchingCoordinates => _isFetchingCoordinates;

  String? get errorMessage => _errorMessage;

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

  saveStoreSettings(StoreSettings storeSettings) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _storeSettingsUseCase.save(storeSettings);
      _settings = storeSettings;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  fetchCnpj(String cnpj) async {
    _isFetchingCnpj = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _cnpjUseCases.fetchCompanyByCnpj(cnpj);
    } catch (e) {
      _errorMessage = 'Failed to fetch CNPJ data: $e';
      return null;
    } finally {
      _isFetchingCnpj = false;
      notifyListeners();
    }
  }

  fetchCep(String cep) async {
    _isFetchingCep = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _cepUseCases.fetchAddressByCep(cep);
    } catch (e) {
      _errorMessage = 'Failed to fetch CEP data: $e';
      return null;
    } finally {
      _isFetchingCep = false;
      notifyListeners();
    }
  }

  Future<Map<dynamic, dynamic>?> fetchCoordinates({
    required String street,
    required String number,
    required String city,
    required String state,
    required String cep,
  }) async {
    _isFetchingCoordinates = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _geocodingUseCases.getCoordinatesFromAddress(
        street: street,
        number: number,
        city: city,
        state: state,
        cep: cep,
      );
    } catch (e) {
      _errorMessage = 'Failed to fetch coordinates: $e';
      return null;
    } finally {
      _isFetchingCoordinates = false;
      notifyListeners();
    }
  }
}

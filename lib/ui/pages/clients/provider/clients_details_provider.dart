import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../entities/client.dart';
import '../../../../modules/cep/cep_spec.dart';
import '../../../../modules/clients/clients_spec.dart';
import '../../../../modules/cnpj/cnpj_spec.dart';
import '../../../../modules/geocoding/geolocating_spec.dart';

/// State provider for viewing, creating, editing, and deleting a [Client],
/// including CNPJ, CEP, and geocoding lookups.
class ClientDetailProvider extends ChangeNotifier {
  final ClientsUseCases _clientsUseCases;
  final CepUseCases _cepUseCases;
  final CnpjUseCases _cnpjUseCases;
  final GeocodingUseCases _geocodingUseCases;

  /// Creates a [ClientDetailProvider] with the required use cases.
  ClientDetailProvider({
    required this._clientsUseCases,
    required this._cepUseCases,
    required this._cnpjUseCases,
    required this._geocodingUseCases,
  });

  Client? _client;
  bool _isLoading = false;
  bool _isFetchingCnpj = false;
  bool _isFetchingCep = false;
  bool _isFetchingCoordinates = false;
  String? _errorMessage;

  /// Currently loaded or active [Client], if any.
  Client? get client => _client;

  /// Whether a load, save, or delete operation is in progress.
  bool get isLoading => _isLoading;

  /// Whether a CNPJ lookup is currently in progress.
  bool get isFetchingCnpj => _isFetchingCnpj;

  /// Whether a CEP address lookup is currently in progress.
  bool get isFetchingCep => _isFetchingCep;

  /// Whether address geocoding is currently in progress.
  bool get isFetchingCoordinates => _isFetchingCoordinates;

  /// Latest error message from a failed operation, if any.
  String? get errorMessage => _errorMessage;

  /// Loads a client by [id] and updates provider state.
  Future<void> loadClient(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _client = await _clientsUseCases.getClientById(id);
    } catch (e) {
      _errorMessage = 'Failed to load client: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears the active [client] and any current error message.
  void clearClient() {
    _client = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Inserts a new [client] or updates an existing one, returning `true` on
  /// success.
  Future<bool> saveClient(Client client) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (client.id == null) {
        await _clientsUseCases.insertClient(client);
      } else {
        await _clientsUseCases.updateClient(client);
      }
      _client = client;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deletes the client with [id], returning `true` on success.
  Future<bool> deleteClient(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _clientsUseCases.deleteClient(id);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete client: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches company details for [cnpj], returning the result map or `null`
  /// on failure.
  Future<Map<String, dynamic>?> fetchCnpj(String cnpj) async {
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

  /// Fetches address details for [cep], returning the result map or `null`
  /// on failure.
  Future<Map<String, dynamic>?> fetchCep(String cep) async {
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

  /// Resolves latitude and longitude coordinates for the given address fields,
  /// returning `null` on failure.
  Future<Map<String, double>?> fetchCoordinates({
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
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../entities/client.dart';
import '../../../../modules/cep/cep_spec.dart';
import '../../../../modules/clients/clients_spec.dart';
import '../../../../modules/cnpj/cnpj_spec.dart';
import '../../../../modules/geocoding/geolocating_spec.dart';

class ClientDetailProvider extends ChangeNotifier {
  final CLientsUseCases _clientsUseCases;
  final CepUseCases _cepUseCases;
  final CnpjUseCases _cnpjUseCases;
  final GeocodingUseCases _geocodingUseCases;

  ClientDetailProvider({
    required CLientsUseCases clientsUseCases,
    required CepUseCases cepUseCases,
    required CnpjUseCases cnpjUseCases,
    required GeocodingUseCases geocodingUseCases,
  }) : _clientsUseCases = clientsUseCases,
       _cepUseCases = cepUseCases,
       _cnpjUseCases = cnpjUseCases,
       _geocodingUseCases = geocodingUseCases;

  Client? _client;
  bool _isLoading = false;
  bool _isFetchingCnpj = false;
  bool _isFetchingCep = false;
  bool _isFetchingCoordinates = false;
  String? _errorMessage;

  Client? get client => _client;

  bool get isLoading => _isLoading;

  bool get isFetchingCnpj => _isFetchingCnpj;

  bool get isFetchingCep => _isFetchingCep;

  bool get isFetchingCoordinates => _isFetchingCoordinates;

  String? get errorMessage => _errorMessage;

  loadClient(int id) async {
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

  void clearClient() {
    _client = null;
    _errorMessage = null;
    notifyListeners();
  }

  saveClient(Client client) async {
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

  fetchCoordinates({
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

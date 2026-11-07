import 'package:flutter/foundation.dart';

import '../../../../../entities/client.dart';
import '../../../../modules/clients/clients_spec.dart';

class ClientsProvider extends ChangeNotifier {
  final CLientsUseCases _clientsUseCases;

  ClientsProvider({required CLientsUseCases clientsUseCases})
    : _clientsUseCases = clientsUseCases;

  List<Client> _clients = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Client> get clients => _clients;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> loadClients() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _clients = await _clientsUseCases.listClients();
    } catch (e) {
      _errorMessage = 'Failed to load clients: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteClientLocallyOrRefresh(int id) async {
    try {
      await _clientsUseCases.deleteClient(id);
      await loadClients();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete client: $e';
      notifyListeners();
      return false;
    }
  }
}

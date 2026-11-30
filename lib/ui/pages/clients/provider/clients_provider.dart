import 'package:flutter/foundation.dart';

import '../../../../../entities/client.dart';
import '../../../../modules/clients/clients_spec.dart';

/// State provider for listing and deleting [Client] records in the UI.
class ClientsProvider extends ChangeNotifier {
  final ClientsUseCases _clientsUseCases;

  /// Creates a [ClientsProvider] backed by [_clientsUseCases].
  ClientsProvider({required this._clientsUseCases});

  List<Client> _clients = [];
  bool _isLoading = false;
  String? _errorMessage;

  /// Current list of clients displayed by the UI.
  List<Client> get clients => _clients;

  /// Whether a client list operation is in progress.
  bool get isLoading => _isLoading;

  /// Latest error message from a failed operation, if any.
  String? get errorMessage => _errorMessage;

  /// Loads clients from [_clientsUseCases] and notifies listeners.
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

  /// Deletes the client with [id] and refreshes the list, returning `true` on
  /// success.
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
import 'package:flutter/foundation.dart';

import '../../../../entities/client.dart';
import '../../../../entities/order.dart';
import '../../../../modules/clients/clients_spec.dart';
import '../../../../modules/orders/order_spec.dart';

/// State provider for loading, displaying, and deleting [Order] entries along
/// with resolved client labels.
class OrdersProvider extends ChangeNotifier {
  /// Use case for querying and deleting orders.
  final OrderUseCase orderUseCase;

  /// Use case for loading clients to resolve order customer names.
  final ClientsUseCases clientsUseCases;

  /// Creates an [OrdersProvider] with the required use cases.
  OrdersProvider({
    required this.orderUseCase,
    required this.clientsUseCases,
  });

  List<Order> _orders = [];
  Map<int, Client> _clientsById = {};
  bool _isLoading = false;
  String? _errorMessage;

  /// Current list of orders displayed by the UI.
  List<Order> get orders => List.unmodifiable(_orders);

  /// Whether an orders list load is currently in progress.
  bool get isLoading => _isLoading;

  /// Latest error message from a failed operation, if any.
  String? get errorMessage => _errorMessage;

  /// Resolves a display name for [clientId], falling back to a numbered label
  /// when missing or blank.
  String clientName(int clientId) {
    final client = _clientsById[clientId];
    final trimmed = client?.name.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : 'Client #$clientId';
  }

  /// Loads orders and client records, updating state and notifying listeners.
  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await orderUseCase.getAllOrders();
      final clients = await clientsUseCases.listClients();

      _clientsById = {
        for (final client in clients)
          if (client.id != null) client.id!: client,
      };
    } catch (e) {
      _errorMessage = 'Failed to load orders: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deletes the order with [id] and refreshes the list, returning `true` on
  /// success.
  Future<bool> deleteOrder(int id) async {
    _errorMessage = null;
    try {
      await orderUseCase.deleteOrder(id);
      await loadOrders();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete order: $e';
      notifyListeners();
      return false;
    }
  }
}
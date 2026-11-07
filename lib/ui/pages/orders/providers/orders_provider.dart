import 'package:flutter/foundation.dart';

import '../../../../entities/order.dart';
import '../../../../modules/orders/order_spec.dart';

class OrdersProvider extends ChangeNotifier {
  final OrderUseCase orderUseCase;

  OrdersProvider({required this.orderUseCase});

  List<Order> _orders = [];

  List<Order> get orders => _orders;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await orderUseCase.getAllOrders();
    } catch (e) {
      _errorMessage = 'Failed to load orders: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteOrder(int id) async {
    try {
      await orderUseCase.deleteOrder(id);
      await loadOrders();
    } catch (e) {
      _errorMessage = 'Failed to delete order: ${e.toString()}';
      notifyListeners();
    }
  }
}

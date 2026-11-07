import '../../entities/order.dart';
import '../../entities/order_item.dart';

abstract class OrderRepository {
  Future<List<Order>> getAllOrders();

  Future<Order?> getOrderById(int id);

  Future<int> saveOrder(Order order, List<OrderItem> items);

  Future<void> deleteOrder(int id);

  Future<List<OrderItem>> getItemsForOrder(int orderId);
}

abstract class OrderUseCase {
  Future<List<Order>> getAllOrders();

  Future<Order?> getOrderById(int id);

  Future<void> saveOrder(Order order, List<OrderItem> items);

  Future<void> deleteOrder(int id);

  // Business rule validation helpers
  bool validateInstallments({
    required PaymentMethod paymentMethod,
    required int installments,
    required double orderSubtotal,
  });

  double calculateShippingCost({
    required double distance,
    required double costPerKm,
    required double minShippingCost,
  });
}

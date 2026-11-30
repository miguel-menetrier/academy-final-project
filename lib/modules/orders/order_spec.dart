import '../../entities/order.dart';
import '../../entities/order_item.dart';

/// Contract for persisting and querying customer orders and their line items.
abstract class OrderRepository {
  /// Returns all active (non-deleted) orders with their associated items.
  Future<List<Order>> getAllOrders();

  /// Retrieves an active order by [id], or `null` if not found.
  Future<Order?> getOrderById(int id);

  /// Inserts a new order or updates an existing one along with its [items],
  /// returning the persisted order ID.
  Future<int> saveOrder(Order order, List<OrderItem> items);

  /// Soft-deletes the order with [id] and its associated line items.
  Future<void> deleteOrder(int id);

  /// Returns all active line items belonging to [orderId].
  Future<List<OrderItem>> getItemsForOrder(int orderId);
}

/// Application use cases and pricing/payment rules for managing orders.
abstract class OrderUseCase {
  /// Returns all active orders.
  Future<List<Order>> getAllOrders();

  /// Retrieves an active order by [id], or `null` if not found.
  Future<Order?> getOrderById(int id);

  /// Validates and saves an [order] and its [items].
  Future<void> saveOrder(Order order, List<OrderItem> items);

  /// Deletes an order by [id].
  Future<void> deleteOrder(int id);

  /// Validates whether [installments] are allowed for [paymentMethod] given
  /// [orderSubtotal].
  bool validateInstallments({
    required PaymentMethod paymentMethod,
    required int installments,
    required double orderSubtotal,
  });

  /// Computes the shipping cost from [distance], [costPerKm], and
  /// [minShippingCost].
  double calculateShippingCost({
    required double distance,
    required double costPerKm,
    required double minShippingCost,
  });
}
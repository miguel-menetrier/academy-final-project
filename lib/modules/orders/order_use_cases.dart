import '../../database/database_helper.dart';
import '../../entities/order.dart';
import '../../entities/order_item.dart';
import 'order_spec.dart';

/// Use case implementation for validating and managing customer orders,
/// installment rules, and shipping cost calculations.
class OrderUseCasesImpl implements OrderUseCase {
  /// Repository used to persist and query orders.
  final OrderRepository orderRepository;

  /// Creates an [OrderUseCasesImpl] backed by [orderRepository].
  OrderUseCasesImpl({required this.orderRepository, required DatabaseHelper databaseHelper});

  @override
  Future<List<Order>> getAllOrders() async {
    return await orderRepository.getAllOrders();
  }

  @override
  Future<Order?> getOrderById(int id) async {
    return await orderRepository.getOrderById(id);
  }

  @override
  Future<void> saveOrder(Order order, List<OrderItem> items) async {
    if (items.isEmpty) {
      throw ArgumentError('An order must contain at least one order item.');
    }

    for (final item in items) {
      if (item.quantity <= 0) {
        throw ArgumentError('Item quantity must be greater than zero.');
      }
      if (item.unitPrice < 0) {
        throw ArgumentError('Item unit price cannot be negative.');
      }
      if (item.discountPercentage < 0 || item.discountPercentage > 100) {
        throw ArgumentError(
          'Item discount percentage must be between 0 and 100.',
        );
      }
    }

    final itemsNetTotal = items.fold<double>(
      0.0,
          (sum, item) => sum + item.totalPrice,
    );

    if (!validateInstallments(
      paymentMethod: order.paymentMethod,
      installments: order.installments,
      orderSubtotal: itemsNetTotal,
    )) {
      throw ArgumentError(
        'Invalid installment configuration for the selected payment method and '
            'order value.',
      );
    }

    await orderRepository.saveOrder(order, items);
  }

  @override
  Future<void> deleteOrder(int id) async {
    await orderRepository.deleteOrder(id);
  }

  @override
  bool validateInstallments({
    required PaymentMethod paymentMethod,
    required int installments,
    required double orderSubtotal,
  }) {
    // Only credit card orders permit multiple installments.
    if (paymentMethod != PaymentMethod.creditCard) {
      return installments == 1;
    }

    if (installments < 1 || installments > 18) {
      return false;
    }

    // Tiered installment caps based on net order subtotal in BRL.
    if (orderSubtotal <= 1000.00) {
      return installments == 1;
    }

    if (orderSubtotal <= 5000.00) {
      return installments <= 10;
    }

    return installments <= 18;
  }

  @override
  double calculateShippingCost({
    required double distance,
    required double costPerKm,
    required double minShippingCost,
  }) {
    final calculatedCost = distance * costPerKm;
    return calculatedCost < minShippingCost ? minShippingCost : calculatedCost;
  }
}
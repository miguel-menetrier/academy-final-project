import '../../database/database_helper.dart';
import '../../entities/order.dart';
import '../../entities/order_item.dart';
import 'order_spec.dart';

class OrderUseCasesImpl implements OrderUseCase {
  final OrderRepository orderRepository;

  OrderUseCasesImpl({
    required this.orderRepository,
    required DatabaseHelper databaseHelper,
  });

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
    // 1. Validate items
    if (items.isEmpty) {
      throw ArgumentError('An order must contain at least one order item.');
    }

    // 2. Validate individual items (discounts and quantities)
    for (var item in items) {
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

    // 3. Validate payment and installments business rules
    double itemsNetTotal = items.fold(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );

    if (!validateInstallments(
      paymentMethod: order.paymentMethod,
      installments: order.installments,
      orderSubtotal: itemsNetTotal,
    )) {
      throw ArgumentError(
        'Invalid installment configuration for the selected payment method and order value.',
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
    // Installments are ONLY allowed for credit card payments
    if (paymentMethod != PaymentMethod.creditCard) {
      return installments == 1;
    }

    if (installments < 1 || installments > 18) {
      return false;
    }

    // Orders below R$ 1,000.00 cannot be paid in installments (must be 1)
    if (orderSubtotal < 1000.00) {
      return installments == 1;
    }

    // Orders above R$ 1,000.00 and up to R$ 5,000.00 -> max 10 installments
    if (orderSubtotal >= 1000.00 && orderSubtotal < 5000.00) {
      return installments <= 10;
    }

    // Orders above R$ 5,000.00 -> up to 18 installments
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

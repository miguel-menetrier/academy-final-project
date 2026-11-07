import 'order_item.dart';

enum PaymentMethod {
  creditCard,
  cash,
  bankTransfer,
  pix;

  String get value {
    switch (this) {
      case PaymentMethod.creditCard:
        return 'credit_card';
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.bankTransfer:
        return 'bank_transfer';
      case PaymentMethod.pix:
        return 'pix';
    }
  }

  static PaymentMethod fromString(String value) {
    switch (value) {
      case 'credit_card':
        return PaymentMethod.creditCard;
      case 'cash':
        return PaymentMethod.cash;
      case 'bank_transfer':
        return PaymentMethod.bankTransfer;
      case 'pix':
        return PaymentMethod.pix;
      default:
        return PaymentMethod.cash;
    }
  }
}

class Order {
  final int? id;
  final String identifier;
  final int clientId;
  final int? carrierId;
  final PaymentMethod paymentMethod;
  final int installments;
  final double totalPrice; // Final stored order total
  final String? deliveryDate;
  final double? distance;
  final String? orderNotes;
  final String? paymentNotes;
  final int isDeleted;
  final List<OrderItem>? items;

  const Order({
    this.id,
    required this.identifier,
    required this.clientId,
    this.carrierId,
    required this.paymentMethod,
    this.installments = 1,
    required this.totalPrice,
    this.deliveryDate,
    this.distance,
    this.orderNotes,
    this.paymentNotes,
    required this.isDeleted,
    this.items,
  });

  /// Computed gross order total before item discounts
  double get grossTotal {
    if (items == null || items!.isEmpty) return 0.0;
    return items!.fold(0.0, (sum, item) => sum + item.grossTotalPrice);
  }

  /// Computed net items total after item discounts (before shipping/surcharges)
  double get itemsNetTotal {
    if (items == null || items!.isEmpty) return 0.0;
    return items!.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'identifier': identifier,
      'client_id': clientId,
      'carrier_id': carrierId,
      'payment_method': paymentMethod.value,
      'installments': installments,
      'total_price': totalPrice,
      'delivery_date': deliveryDate,
      'distance': distance,
      'order_notes': orderNotes,
      'payment_notes': paymentNotes,
      'is_deleted': isDeleted,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map, {List<OrderItem>? items}) {
    return Order(
      id: map['id'] as int?,
      identifier: map['identifier'] as String,
      clientId: map['client_id'] as int,
      carrierId: map['carrier_id'] as int?,
      paymentMethod: PaymentMethod.fromString(map['payment_method'] as String),
      installments: map['installments'] as int? ?? 1,
      totalPrice: (map['total_price'] as num).toDouble(),
      deliveryDate: map['delivery_date'] as String?,
      distance: (map['distance'] as num?)?.toDouble(),
      orderNotes: map['order_notes'] as String?,
      paymentNotes: map['payment_notes'] as String?,
      isDeleted: map['is_deleted'] as int,
      items: items,
    );
  }
}

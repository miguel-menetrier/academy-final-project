import 'order_item.dart';

/// Supported payment methods for an order.
enum PaymentMethod {
  /// Credit card payment, optionally split into installments.
  creditCard,

  /// Cash payment.
  cash,

  /// Bank transfer (TED or DOC).
  bankTransfer,

  /// Instant payment via PIX.
  pix;

  /// Database string identifier for this payment method.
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

  /// Parses a stored payment method string into a [PaymentMethod], defaulting
  /// to [PaymentMethod.cash] for unrecognized values.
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

/// Represents a customer order and its associated line items.
class Order {
  /// Unique identifier in local persistence.
  final int? id;

  /// Human-readable order code or identifier.
  final String identifier;

  /// Identifier of the client placing the order.
  final int clientId;

  /// Identifier of the assigned shipping carrier, if any.
  final int? carrierId;

  /// Selected payment method.
  final PaymentMethod paymentMethod;

  /// Number of payment installments.
  final int installments;

  /// Final stored order total.
  final double totalPrice;

  /// Scheduled delivery date string, if set.
  final String? deliveryDate;

  /// Route distance in kilometers or meters as recorded for the order.
  final double? distance;

  /// General notes attached to the order.
  final String? orderNotes;

  /// Payment-specific notes or terms.
  final String? paymentNotes;

  /// Soft-delete flag (`0` for active, `1` for deleted).
  final int isDeleted;

  /// Line items belonging to this order, when loaded.
  final List<OrderItem>? items;

  /// Creates an [Order] instance.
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

  /// Computed gross order total before item discounts.
  double get grossTotal {
    if (items == null || items!.isEmpty) return 0.0;
    return items!.fold(0.0, (sum, item) => sum + item.grossTotalPrice);
  }

  /// Computed net items total after item discounts, before shipping or
  /// surcharges.
  double get itemsNetTotal {
    if (items == null || items!.isEmpty) return 0.0;
    return items!.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  /// Serializes this order into a database map.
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

  /// Creates an [Order] from a database map and optional [items].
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
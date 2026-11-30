/// Represents a single line item within a customer [Order].
class OrderItem {
  /// Unique identifier in local persistence.
  final int? id;

  /// Identifier of the parent order.
  final int orderId;

  /// Identifier of the ordered product.
  final int productId;

  /// Ordered unit quantity.
  final int quantity;

  /// Price per single unit before discount.
  final double unitPrice;

  /// Percentage discount applied to this line item.
  final double discountPercentage;

  /// Final line item total after discount.
  final double totalPrice;

  /// Soft-delete flag (`0` for active, `1` for deleted).
  final int isDeleted;

  /// Creates an [OrderItem] instance.
  const OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    this.discountPercentage = 0.0,
    required this.totalPrice,
    required this.isDeleted,
  });

  /// Computed gross total for this item before discount.
  double get grossTotalPrice => quantity * unitPrice;

  /// Serializes this order item into a database map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'discount_percentage': discountPercentage,
      'total_price': totalPrice,
      'is_deleted': isDeleted,
    };
  }

  /// Creates an [OrderItem] from a database map.
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      productId: map['product_id'] as int,
      quantity: map['quantity'] as int,
      unitPrice: (map['unit_price'] as num).toDouble(),
      discountPercentage:
      (map['discount_percentage'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (map['total_price'] as num).toDouble(),
      isDeleted: map['is_deleted'] as int,
    );
  }
}
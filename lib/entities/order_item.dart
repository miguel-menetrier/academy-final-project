class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final int quantity;
  final double unitPrice;
  final double discountPercentage;
  final double totalPrice; // Final item total after discount
  final int isDeleted;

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

  /// Computed gross total for this item before discount (quantity * unitPrice)
  double get grossTotalPrice => quantity * unitPrice;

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

/// Represents a single image associated with a [Product].
class ProductImage {
  /// Unique identifier in local persistence.
  final int? id;

  /// Identifier of the parent product.
  final int productId;

  /// Local file path or asset path to the image.
  final String imagePath;

  /// Soft-delete flag (`0` for active, `1` for deleted).
  final int isDeleted;

  /// Creates a [ProductImage] instance.
  const ProductImage({
    this.id,
    required this.productId,
    required this.imagePath,
    required this.isDeleted,
  });

  /// Serializes this product image into a database map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'image_path': imagePath,
      'is_deleted': isDeleted,
    };
  }

  /// Creates a [ProductImage] from a database map.
  factory ProductImage.fromMap(Map<String, dynamic> map) {
    return ProductImage(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      imagePath: map['image_path'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }
}
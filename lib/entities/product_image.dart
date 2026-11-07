class ProductImage {
  final int? id;
  final int productId;
  final String imagePath;
  final int isDeleted;

  const ProductImage({
    this.id,
    required this.productId,
    required this.imagePath,
    required this.isDeleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'image_path': imagePath,
      'is_deleted': isDeleted,
    };
  }

  factory ProductImage.fromMap(Map<String, dynamic> map) {
    return ProductImage(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      imagePath: map['image_path'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }
}

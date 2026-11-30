import 'product_image.dart';

/// Represents a product catalog item and its associated images.
class Product {
  /// Unique identifier in local persistence.
  final int? id;

  /// Product display name.
  final String name;

  /// Brand or manufacturer name.
  final String brand;

  /// Optional barcode or EAN identifier.
  final String? barcode;

  /// Optional product description.
  final String? description;

  /// Base unit price of the product.
  final double price;

  /// Soft-delete flag (`0` for active, `1` for deleted).
  final int isDeleted;

  /// Images associated with this product, when loaded.
  final List<ProductImage>? images;

  /// Creates a [Product] instance.
  const Product({
    this.id,
    required this.name,
    required this.brand,
    this.barcode,
    this.description,
    required this.price,
    required this.isDeleted,
    this.images,
  });

  /// Serializes this product into a database map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'barcode': barcode,
      'description': description,
      'price': price,
      'is_deleted': isDeleted,
    };
  }

  /// Creates a [Product] from a database map and optional [images].
  factory Product.fromMap(
      Map<String, dynamic> map, {
        List<ProductImage>? images,
      }) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      brand: map['brand'] as String,
      barcode: map['barcode'] as String?,
      description: map['description'] as String?,
      price: map['price'] as double,
      isDeleted: map['is_deleted'] as int,
      images: images,
    );
  }
}
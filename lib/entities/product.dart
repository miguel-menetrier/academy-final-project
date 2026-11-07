import 'product_image.dart';

class Product {
  final int? id;
  final String name;
  final String brand;
  final String? barcode;
  final String? description;
  final double price;
  final int isDeleted;
  final List<ProductImage>? images;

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

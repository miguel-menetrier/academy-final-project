import 'package:sqflite/sqflite.dart';

import '../../../../entities/product.dart';
import '../../../../entities/product_image.dart';
import '../../../database/database_helper.dart';
import 'products_spec.dart';

/// SQLite-backed implementation of [ProductRepository].
class ProductSqliteRepository implements ProductRepository {
  /// Database provider used to execute product and product-image queries.
  final DatabaseHelper databaseHelper;

  /// Creates a [ProductSqliteRepository] with the given [databaseHelper].
  ProductSqliteRepository({required this.databaseHelper});

  @override
  Future<List<Product>> getAllProducts() async {
    final db = await databaseHelper.database;

    final productMaps = await db.query(
      'products',
      where: 'is_deleted = ?',
      whereArgs: [0],
    );

    final products = <Product>[];
    for (final map in productMaps) {
      final productId = map['id'] as int;
      final images = await getImagesForProduct(productId);
      products.add(Product.fromMap(map, images: images));
    }

    return products;
  }

  @override
  Future<Product?> getProductById(int id) async {
    final db = await databaseHelper.database;

    final result = await db.query(
      'products',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    final images = await getImagesForProduct(id);
    return Product.fromMap(result.first, images: images);
  }

  @override
  Future<int> saveProduct(Product product, List<String> newImagePaths) async {
    final db = await databaseHelper.database;
    final map = product.toMap();

    var productId = 0;

    await db.transaction((txn) async {
      if (product.id == null) {
        productId = await txn.insert(
          'products',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } else {
        productId = product.id!;
        map['id'] = productId;
        await txn.update(
          'products',
          map,
          where: 'id = ?',
          whereArgs: [productId],
        );
      }

      // Append only newly added image paths to preserve existing gallery items.
      for (final path in newImagePaths) {
        await txn.insert('product_images', {
          'product_id': productId,
          'image_path': path,
          'is_deleted': 0,
        });
      }
    });

    return product.id ?? productId;
  }

  @override
  Future<void> deleteProduct(int id) async {
    final db = await databaseHelper.database;

    await db.transaction((txn) async {
      // Soft-delete both the product and its images to retain history.
      await txn.update(
        'products',
        {'is_deleted': 1},
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.update(
        'product_images',
        {'is_deleted': 1},
        where: 'product_id = ?',
        whereArgs: [id],
      );
    });
  }

  @override
  Future<void> deleteProductImage(int imageId) async {
    final db = await databaseHelper.database;
    await db.update(
      'product_images',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [imageId],
    );
  }

  @override
  Future<List<ProductImage>> getImagesForProduct(int productId) async {
    final db = await databaseHelper.database;

    final imageMaps = await db.query(
      'product_images',
      where: 'product_id = ? AND is_deleted = ?',
      whereArgs: [productId, 0],
    );

    return imageMaps.map(ProductImage.fromMap).toList();
  }
}
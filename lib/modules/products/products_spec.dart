import '../../entities/product.dart';
import '../../entities/product_image.dart';

/// Contract for persisting and querying [Product] records and their gallery
/// images.
abstract class ProductRepository {
  /// Returns all active (non-deleted) products with their associated images.
  Future<List<Product>> getAllProducts();

  /// Retrieves an active product by [id], or `null` if not found.
  Future<Product?> getProductById(int id);

  /// Inserts a new product or updates an existing one, appending
  /// [newImagePaths] and returning the persisted product ID.
  Future<int> saveProduct(Product product, List<String> newImagePaths);

  /// Soft-deletes the product with [id] and its associated images.
  Future<void> deleteProduct(int id);

  /// Soft-deletes a single product image by [imageId].
  Future<void> deleteProductImage(int imageId);

  /// Returns all active [ProductImage] records belonging to [productId].
  Future<List<ProductImage>> getImagesForProduct(int productId);
}

/// Application use cases for managing products, image selection, and
/// product image removal.
abstract class ProductUseCase {
  /// Returns all active products.
  Future<List<Product>> getAllProducts();

  /// Retrieves an active product by [id], or `null` if not found.
  Future<Product?> getProductById(int id);

  /// Validates and saves a [product], optionally attaching [newImagePaths].
  Future<void> saveProduct(Product product, {List<String>? newImagePaths});

  /// Deletes a product by [id].
  Future<void> deleteProduct(int id);

  /// Captures a photo from the device camera and returns its file path, or
  /// `null` if cancelled.
  Future<String?> pickImageFromCamera();

  /// Selects an image from the device gallery and returns its file path, or
  /// `null` if cancelled.
  Future<String?> pickImageFromGallery();

  /// Removes the product image with [imageId] and cleans up its file at
  /// [imagePath].
  Future<void> deleteProductImage(int imageId, String imagePath);
}
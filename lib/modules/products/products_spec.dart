import '../../entities/product.dart';
import '../../entities/product_image.dart';

abstract class ProductRepository {
  Future<List<Product>> getAllProducts();

  Future<Product?> getProductById(int id);

  Future<int> saveProduct(Product product, List<String> newImagePaths);

  Future<void> deleteProduct(int id);

  Future<void> deleteProductImage(int imageId);

  Future<List<ProductImage>> getImagesForProduct(int productId);
}

abstract class ProductUseCase {
  Future<List<Product>> getAllProducts();

  Future<Product?> getProductById(int id);

  Future<void> saveProduct(Product product, {List<String>? newImagePaths});

  Future<void> deleteProduct(int id);

  Future<String?> pickImageFromCamera();

  Future<String?> pickImageFromGallery();

  Future<void> deleteProductImage(int imageId, String imagePath);
}

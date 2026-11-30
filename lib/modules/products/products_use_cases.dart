import '../../database/image_picker_datasource.dart';
import '../../entities/product.dart';
import 'products_spec.dart';

/// Use case implementation for managing [Product] records, image picking,
/// and physical/database image cleanup.
class ProductUseCases implements ProductUseCase {
  /// Repository used to persist and query product records.
  final ProductRepository productRepository;

  /// Repository used for camera/gallery image selection and file deletion.
  final FileRepository fileRepository;

  /// Creates a [ProductUseCases] backed by [productRepository] and
  /// [fileRepository].
  ProductUseCases({
    required this.productRepository,
    required this.fileRepository,
  });

  @override
  Future<List<Product>> getAllProducts() async {
    return await productRepository.getAllProducts();
  }

  @override
  Future<Product?> getProductById(int id) async {
    return await productRepository.getProductById(id);
  }

  @override
  Future<void> saveProduct(
      Product product, {
        List<String>? newImagePaths,
      }) async {
    if (product.name.trim().isEmpty) {
      throw ArgumentError('Product name cannot be empty.');
    }
    if (product.brand.trim().isEmpty) {
      throw ArgumentError('Product brand cannot be empty.');
    }
    if (product.price < 0) {
      throw ArgumentError('Product price cannot be negative.');
    }

    await productRepository.saveProduct(product, newImagePaths ?? []);
  }

  @override
  Future<void> deleteProduct(int id) async {
    // Remove associated image files before marking the product as deleted.
    final product = await productRepository.getProductById(id);
    if (product != null && product.images != null) {
      for (final image in product.images!) {
        try {
          await fileRepository.deleteImage(image.imagePath);
        } catch (_) {
          // Ignore individual file errors so remaining cleanup and DB delete
          // proceed.
        }
      }
    }
    await productRepository.deleteProduct(id);
  }

  @override
  Future<String?> pickImageFromCamera() async {
    return await fileRepository.pickImageFromCamera();
  }

  @override
  Future<String?> pickImageFromGallery() async {
    return await fileRepository.pickImageFromGallery();
  }

  @override
  Future<void> deleteProductImage(int imageId, String imagePath) async {
    // Delete the file on disk first, tolerating already-missing files.
    try {
      await fileRepository.deleteImage(imagePath);
    } catch (_) {
      // Proceed with soft-deleting the database record even if the file is gone
    }
    await productRepository.deleteProductImage(imageId);
  }
}
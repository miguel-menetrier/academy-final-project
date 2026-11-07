import '../../database/image_picker_datasource.dart';
import '../../entities/product.dart';
import 'products_spec.dart';

class ProductUseCases implements ProductUseCase {
  final ProductRepository productRepository;
  final FileRepository fileRepository;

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
    // Business validation rules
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
    // Coordinate file cleanup before soft/hard deleting product data
    final product = await productRepository.getProductById(id);
    if (product != null && product.images != null) {
      for (var image in product.images!) {
        try {
          await fileRepository.deleteImage(image.imagePath);
        } catch (_) {
          // Log or ignore individual file deletion failures gracefully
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
    // Delete file from device storage first, then remove record from database
    try {
      await fileRepository.deleteImage(imagePath);
    } catch (_) {
      // Proceed even if physical file is already missing
    }
    await productRepository.deleteProductImage(imageId);
  }
}

import 'package:flutter/foundation.dart';

import '../../../../entities/product.dart';
import '../../../../entities/product_image.dart';
import '../../../../modules/products/products_spec.dart';

/// State provider managing product creation, editing, deletion, and image
/// selection for a single [Product].
class ProductDetailProvider extends ChangeNotifier {
  /// Use case for product persistence, deletion, and image operations.
  final ProductUseCase productUseCase;

  /// Creates a [ProductDetailProvider] with the required [productUseCase].
  ProductDetailProvider({required this.productUseCase});

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  Product? _product;
  final List<String> _newImagePaths = [];
  final List<ProductImage> _existingImages = [];

  /// Whether existing product details are loading.
  bool get isLoading => _isLoading;

  /// Whether a save or delete operation is in progress.
  bool get isSaving => _isSaving;

  /// Latest error message from a failed operation, if any.
  String? get errorMessage => _errorMessage;

  /// Loaded product being edited, or `null` when creating a new product.
  Product? get product => _product;

  /// Newly picked local image paths queued for upload/persistence on save.
  List<String> get newImagePaths => List.unmodifiable(_newImagePaths);

  /// Existing persisted images associated with [_product].
  List<ProductImage> get existingImages => List.unmodifiable(_existingImages);

  String? _normalizeOptionalText(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Loads product details for [productId], or resets draft state when `null`.
  Future<void> loadProduct(int? productId) async {
    _errorMessage = null;

    if (productId == null) {
      _product = null;
      _newImagePaths.clear();
      _existingImages.clear();
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _product = await productUseCase.getProductById(productId);
      _existingImages
        ..clear()
        ..addAll(_product?.images ?? const []);
      _newImagePaths.clear();
    } catch (e) {
      _errorMessage = 'Failed to load product details: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _pickImage(Future<String?> Function() picker) async {
    _errorMessage = null;
    try {
      final path = await picker();
      if (path != null) {
        _newImagePaths.add(path);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to pick image: $e';
      notifyListeners();
    }
  }

  /// Captures a new product photo using the camera.
  Future<void> pickImageFromCamera() =>
      _pickImage(productUseCase.pickImageFromCamera);

  /// Picks an existing product image from the device gallery.
  Future<void> pickImageFromGallery() =>
      _pickImage(productUseCase.pickImageFromGallery);

  /// Removes a newly picked image at [index] before saving.
  void removeNewImage(int index) {
    if (index < 0 || index >= _newImagePaths.length) return;
    _newImagePaths.removeAt(index);
    notifyListeners();
  }

  /// Removes an existing [image] and deletes it in persistence when persisted.
  Future<void> deleteExistingImage(ProductImage image) async {
    _errorMessage = null;
    try {
      if (image.id != null) {
        await productUseCase.deleteProductImage(image.id!, image.imagePath);
        _existingImages.removeWhere((img) => img.id == image.id);
      } else {
        _existingImages.remove(image);
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to delete image: $e';
      notifyListeners();
    }
  }

  /// Deletes the product with [id] and clears local state, returning `true` on
  /// success.
  Future<bool> deleteProduct(int id) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await productUseCase.deleteProduct(id);
      _product = null;
      _existingImages.clear();
      _newImagePaths.clear();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete product: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Validates and persists the product along with remaining existing images
  /// and
  /// newly added image paths, returning `true` on success.
  Future<bool> saveProduct({
    required String name,
    required String brand,
    String? barcode,
    String? description,
    required double price,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final productToSave = Product(
        id: _product?.id,
        name: name.trim(),
        brand: brand.trim(),
        barcode: _normalizeOptionalText(barcode),
        description: _normalizeOptionalText(description),
        price: price,
        isDeleted: 0,
        images: List<ProductImage>.from(_existingImages),
      );

      await productUseCase.saveProduct(
        productToSave,
        newImagePaths: List<String>.from(_newImagePaths),
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
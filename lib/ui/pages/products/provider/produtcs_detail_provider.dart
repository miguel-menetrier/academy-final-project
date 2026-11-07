import 'package:flutter/foundation.dart';

import '../../../../entities/product.dart';
import '../../../../entities/product_image.dart';
import '../../../../modules/products/products_spec.dart';

class ProductDetailProvider extends ChangeNotifier {
  final ProductUseCase productUseCase;

  ProductDetailProvider({required this.productUseCase});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  Product? _product;

  Product? get product => _product;

  // Local lists to manage images during create/edit flow
  final List<String> _newImagePaths = [];

  List<String> get newImagePaths => _newImagePaths;

  final List<ProductImage> _existingImages = [];

  List<ProductImage> get existingImages => _existingImages;

  Future<void> loadProduct(int? productId) async {
    if (productId == null) {
      _product = null;
      _newImagePaths.clear();
      _existingImages.clear();
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _product = await productUseCase.getProductById(productId);
      _existingImages.clear();
      if (_product?.images != null) {
        _existingImages.addAll(_product!.images!);
      }
      _newImagePaths.clear();
    } catch (e) {
      _errorMessage = 'Failed to load product details: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pickImageFromCamera() async {
    try {
      final path = await productUseCase.pickImageFromCamera();
      if (path != null) {
        _newImagePaths.add(path);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to pick image: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> pickImageFromGallery() async {
    try {
      final path = await productUseCase.pickImageFromGallery();
      if (path != null) {
        _newImagePaths.add(path);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to pick image: ${e.toString()}';
      notifyListeners();
    }
  }

  void removeNewImage(int index) {
    _newImagePaths.removeAt(index);
    notifyListeners();
  }

  Future<void> deleteExistingImage(ProductImage image) async {
    try {
      if (image.id != null) {
        await productUseCase.deleteProductImage(image.id!, image.imagePath);
        _existingImages.removeWhere((img) => img.id == image.id);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to delete image: ${e.toString()}';
      notifyListeners();
    }
  }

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
        name: name,
        brand: brand,
        barcode: barcode?.isEmpty ?? true ? null : barcode,
        description: description?.isEmpty ?? true ? null : description,
        price: price,
        isDeleted: 0,
        images: _existingImages,
      );

      await productUseCase.saveProduct(
        productToSave,
        newImagePaths: _newImagePaths,
      );

      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}

import 'package:flutter/foundation.dart';

import '../../../../entities/product.dart';
import '../../../../modules/products/products_spec.dart';

class ProductsProvider extends ChangeNotifier {
  final ProductUseCase productUseCase;

  ProductsProvider({required this.productUseCase});

  List<Product> _products = [];

  List<Product> get products => _products;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await productUseCase.getAllProducts();
    } catch (e) {
      _errorMessage = 'Failed to load products: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await productUseCase.deleteProduct(id);
      await loadProducts();
    } catch (e) {
      _errorMessage = 'Failed to delete product: ${e.toString()}';
      notifyListeners();
    }
  }
}

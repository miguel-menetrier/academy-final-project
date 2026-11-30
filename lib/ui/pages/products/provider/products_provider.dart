import 'package:flutter/foundation.dart';

import '../../../../entities/product.dart';
import '../../../../modules/products/products_spec.dart';

/// State provider for loading and exposing catalog [Product] entries.
class ProductsProvider extends ChangeNotifier {
  /// Use case for retrieving products.
  final ProductUseCase productUseCase;

  /// Creates a [ProductsProvider] with the required [productUseCase].
  ProductsProvider({required this.productUseCase});

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  /// Loaded products available in the catalog.
  List<Product> get products => List.unmodifiable(_products);

  /// Whether a product load operation is in progress.
  bool get isLoading => _isLoading;

  /// Latest error message from a failed product load, if any.
  String? get errorMessage => _errorMessage;

  /// Fetches all products and updates loading, data, and error state.
  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await productUseCase.getAllProducts();
    } catch (e) {
      _errorMessage = 'Failed to load products: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
import 'package:flutter/foundation.dart';

import '../../../../entities/carrier.dart';
import '../../../../modules/carriers/carriers_spec.dart';

/// State provider for listing and deleting [Carrier] entries in the UI.
class CarriersProvider extends ChangeNotifier {
  final CarriersUseCases _carriersUseCases;

  /// Creates a [CarriersProvider] backed by [_carriersUseCases].
  CarriersProvider({required this._carriersUseCases});

  List<Carrier> _carriers = [];
  bool _isLoading = false;
  String? _errorMessage;

  /// Current list of carriers displayed by the UI.
  List<Carrier> get carriers => _carriers;

  /// Whether a carrier list operation is in progress.
  bool get isLoading => _isLoading;

  /// Latest error message from a failed operation, if any.
  String? get errorMessage => _errorMessage;

  /// Loads carriers from [_carriersUseCases] and notifies listeners.
  Future<void> loadCarriers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _carriers = await _carriersUseCases.listCarriers();
    } catch (e) {
      _errorMessage = 'Failed to load carriers: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deletes the carrier with [id] and refreshes the list, returning `true` on
  /// success.
  Future<bool> deleteCarrierLocallyOrRefresh(int id) async {
    try {
      await _carriersUseCases.deleteCarrier(id);
      await loadCarriers();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete carrier: $e';
      notifyListeners();
      return false;
    }
  }
}
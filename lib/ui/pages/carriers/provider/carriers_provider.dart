import 'package:flutter/foundation.dart';

import '../../../../entities/carrier.dart';
import '../../../../modules/carriers/carriers_spec.dart';

class CarriersProvider extends ChangeNotifier {
  final CarriersUseCases _carriersUseCases;

  CarriersProvider({required CarriersUseCases carriersUseCases})
    : _carriersUseCases = carriersUseCases;

  List<Carrier> _carriers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Carrier> get carriers => _carriers;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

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

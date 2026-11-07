import 'package:flutter/foundation.dart';

import '../../../../entities/carrier.dart';
import '../../../../modules/carriers/carriers_spec.dart';
import '../../../../modules/cnpj/cnpj_spec.dart';

class CarrierDetailProvider extends ChangeNotifier {
  final CarriersUseCases _carriersUseCases;
  final CnpjUseCases _cnpjUseCases;

  CarrierDetailProvider({
    required CarriersUseCases carriersUseCases,
    required CnpjUseCases cnpjUseCases,
  }) : _carriersUseCases = carriersUseCases,
       _cnpjUseCases = cnpjUseCases;

  Carrier? _carrier;
  bool _isLoading = false;
  bool _isFetchingCnpj = false;
  String? _errorMessage;

  Carrier? get carrier => _carrier;

  bool get isLoading => _isLoading;

  bool get isFetchingCnpj => _isFetchingCnpj;

  String? get errorMessage => _errorMessage;

  Future<void> loadCarrier(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _carrier = await _carriersUseCases.getCarrierById(id);
    } catch (e) {
      _errorMessage = 'Failed to load carrier: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearCarrier() {
    _carrier = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> saveCarrier(Carrier carrier) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (carrier.id == null) {
        await _carriersUseCases.insertCarrier(carrier);
      } else {
        await _carriersUseCases.updateCarrier(carrier);
      }
      _carrier = carrier;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCarrier(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _carriersUseCases.deleteCarrier(id);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete carrier: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  fetchCnpj(String cnpj) async {
    _isFetchingCnpj = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _cnpjUseCases.fetchCompanyByCnpj(cnpj);
    } catch (e) {
      _errorMessage = 'Failed to fetch CNPJ data: $e';
      return null;
    } finally {
      _isFetchingCnpj = false;
      notifyListeners();
    }
  }
}

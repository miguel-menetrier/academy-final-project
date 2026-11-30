import 'package:flutter/foundation.dart';

import '../../../../entities/carrier.dart';
import '../../../../modules/carriers/carriers_spec.dart';
import '../../../../modules/cnpj/cnpj_spec.dart';

/// State provider for viewing, creating, editing, and deleting a [Carrier],
/// including CNPJ lookup support.
class CarrierDetailProvider extends ChangeNotifier {
  final CarriersUseCases _carriersUseCases;
  final CnpjUseCases _cnpjUseCases;

  /// Creates a [CarrierDetailProvider] with the required use cases.
  CarrierDetailProvider({
    required this._carriersUseCases,
    required this._cnpjUseCases,
  });

  Carrier? _carrier;
  bool _isLoading = false;
  bool _isFetchingCnpj = false;
  String? _errorMessage;

  /// Currently loaded or active [Carrier], if any.
  Carrier? get carrier => _carrier;

  /// Whether a load, save, or delete operation is in progress.
  bool get isLoading => _isLoading;

  /// Whether a CNPJ lookup is currently in progress.
  bool get isFetchingCnpj => _isFetchingCnpj;

  /// Latest error message from a failed operation, if any.
  String? get errorMessage => _errorMessage;

  /// Loads a carrier by [id] and updates provider state.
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

  /// Clears the active [carrier] and any current error message.
  void clearCarrier() {
    _carrier = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Inserts a new [carrier] or updates an existing one, returning `true` on
  /// success.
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

  /// Deletes the carrier with [id], returning `true` on success.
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

  /// Fetches company details for [cnpj], updating loading and error state.
  Future<dynamic> fetchCnpj(String cnpj) async {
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
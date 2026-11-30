import '../../../entities/store_settings.dart';
import 'store_settings_spec.dart';

/// Use case implementation for validating and persisting [StoreSettings].
class StoreSettingsUseCaseImpl implements StoreSettingsUseCase {
  static final RegExp _nonDigitsRegex = RegExp(r'\D');
  static final RegExp _repeatedDigitsRegex = RegExp(r'^(\d)\1{13}$');

  /// Repository used to load and save store settings.
  final StoreSettingsRepository repository;

  /// Creates a [StoreSettingsUseCaseImpl] backed by [repository].
  StoreSettingsUseCaseImpl(this.repository);

  @override
  Future<StoreSettings?> loadStoreSettings() async {
    return await repository.loadStoreSettings();
  }

  @override
  Future<void> save(StoreSettings storeSettings) async {
    _validateStoreSettings(storeSettings);
    await repository.save(storeSettings);
  }

  void _validateStoreSettings(StoreSettings settings) {
    if (settings.storeName.trim().isEmpty) {
      throw ArgumentError('Store name cannot be empty.');
    }
    if (settings.corporateName.trim().isEmpty) {
      throw ArgumentError('Corporate name cannot be empty.');
    }
    if (settings.cnpj.trim().isEmpty || !_isValidCnpj(settings.cnpj)) {
      throw ArgumentError('Invalid or empty CNPJ provided for the store.');
    }
    if (settings.logoPath.trim().isEmpty) {
      throw ArgumentError('Logo path cannot be empty.');
    }
    if (settings.state.trim().isEmpty) {
      throw ArgumentError('State cannot be empty.');
    }
    if (settings.city.trim().isEmpty) {
      throw ArgumentError('City cannot be empty.');
    }
    if (settings.cep.trim().isEmpty) {
      throw ArgumentError('CEP cannot be empty.');
    }
    if (settings.street.trim().isEmpty) {
      throw ArgumentError('Street cannot be empty.');
    }
    if (settings.number.trim().isEmpty) {
      throw ArgumentError('Number cannot be empty.');
    }
    if (settings.latitude.isNaN || settings.latitude == 0.0) {
      throw ArgumentError('Invalid latitude coordinate.');
    }
    if (settings.longitude.isNaN || settings.longitude == 0.0) {
      throw ArgumentError('Invalid longitude coordinate.');
    }
  }

  bool _isValidCnpj(String cnpj) {
    final numbers = cnpj.replaceAll(_nonDigitsRegex, '');

    if (numbers.length != 14 || _repeatedDigitsRegex.hasMatch(numbers)) {
      return false;
    }

    final digits = numbers.split('').map(int.parse).toList();

    var sum = 0;
    var weight = 5;
    for (var i = 0; i < 12; i++) {
      sum += digits[i] * weight;
      weight = (weight == 2) ? 9 : weight - 1;
    }
    var digit1 = sum % 11;
    digit1 = (digit1 < 2) ? 0 : 11 - digit1;
    if (digits[12] != digit1) return false;

    sum = 0;
    weight = 6;
    for (var i = 0; i < 13; i++) {
      sum += digits[i] * weight;
      weight = (weight == 2) ? 9 : weight - 1;
    }
    var digit2 = sum % 11;
    digit2 = (digit2 < 2) ? 0 : 11 - digit2;
    if (digits[13] != digit2) return false;

    return true;
  }
}
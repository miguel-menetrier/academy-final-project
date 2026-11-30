import '../../entities/carrier.dart';
import 'carriers_spec.dart';

/// Use case implementation for validating and managing shipping carriers.
class CarriersUseCasesImpl implements CarriersUseCases {
  /// Repository used to persist and query carrier records.
  final CarriersRepository repository;

  /// Creates a [CarriersUseCasesImpl] backed by [repository].
  CarriersUseCasesImpl(this.repository);

  @override
  Future<void> insertCarrier(Carrier carrier) async {
    await _validateCarrier(carrier);
    await repository.insertCarrier(carrier);
  }

  @override
  Future<void> updateCarrier(Carrier carrier) async {
    await _validateCarrier(carrier);
    await repository.updateCarrier(carrier);
  }

  @override
  Future<void> deleteCarrier(int id) async {
    await repository.deleteCarrier(id);
  }

  @override
  Future<Carrier> getCarrierById(int id) async {
    return await repository.getCarrierById(id);
  }

  @override
  Future<List<Carrier>> listCarriers() async {
    return await repository.listCarriers();
  }

  Future<void> _validateCarrier(Carrier carrier) async {
    if (carrier.name.trim().isEmpty) {
      throw ArgumentError('Carrier name cannot be empty.');
    }
    if (carrier.corporateName.trim().isEmpty) {
      throw ArgumentError('Corporate name cannot be empty.');
    }
    if (carrier.cnpj.trim().isEmpty || !_isValidCnpj(carrier.cnpj)) {
      throw ArgumentError('Invalid or empty CNPJ provided for the carrier.');
    }

    // Check if CNPJ is already registered.
    final exists = await repository.cnpjExists(
      carrier.cnpj,
      excludeCarrierId: carrier.id,
    );
    if (exists) {
      throw ArgumentError('A carrier with this CNPJ is already registered.');
    }

    if (carrier.costPerKm.isNaN || carrier.costPerKm < 0) {
      throw ArgumentError('Cost per km cannot be negative.');
    }
    if (carrier.minimumPrice.isNaN || carrier.minimumPrice < 0) {
      throw ArgumentError('Minimum price cannot be negative.');
    }
  }

  bool _isValidCnpj(String cnpj) {
    final numbers = cnpj.replaceAll(RegExp(r'\D'), '');

    if (numbers.length != 14) return false;

    if (RegExp(r'^(\d)\1{13}$').hasMatch(numbers)) return false;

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
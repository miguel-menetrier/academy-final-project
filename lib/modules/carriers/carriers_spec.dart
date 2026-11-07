import '../../entities/carrier.dart';

abstract class CarriersRepository {
  Future<void> insertCarrier(Carrier carrier);

  Future<void> updateCarrier(Carrier carrier);

  Future<void> deleteCarrier(int id);

  Future<Carrier> getCarrierById(int id);

  Future<List<Carrier>> listCarriers();

  Future<bool> cnpjExists(String cnpj, {int? excludeCarrierId});
}

abstract class CarriersUseCases {
  Future<void> insertCarrier(Carrier carrier);

  Future<void> updateCarrier(Carrier carrier);

  Future<void> deleteCarrier(int id);

  Future<Carrier> getCarrierById(int id);

  Future<List<Carrier>> listCarriers();
}

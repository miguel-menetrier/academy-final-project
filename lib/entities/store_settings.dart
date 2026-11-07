class StoreSettings {
  final int? id;
  final String storeName;
  final String corporateName;
  final String cnpj;
  final String logoPath;
  final String state;
  final String city;
  final String cep;
  final String street;
  final String number;
  final double latitude;
  final double longitude;

  const StoreSettings({
    this.id,
    required this.storeName,
    required this.corporateName,
    required this.cnpj,
    required this.logoPath,
    required this.state,
    required this.city,
    required this.cep,
    required this.street,
    required this.number,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'store_name': storeName,
      'corporate_name': corporateName,
      'cnpj': cnpj,
      'logo_path': logoPath,
      'state': state,
      'city': city,
      'cep': cep,
      'street': street,
      'number': number,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory StoreSettings.fromMap(Map<String, dynamic> map) {
    return StoreSettings(
      id: map['id'] as int?,
      storeName: map['store_name'] as String,
      corporateName: map['corporate_name'] as String,
      cnpj: map['cnpj'] as String,
      logoPath: map['logo_path'] as String,
      state: map['state'] as String,
      city: map['city'] as String,
      cep: map['cep'] as String,
      street: map['street'] as String,
      number: map['number'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
    );
  }
}

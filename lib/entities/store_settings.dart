/// Represents store configuration and address details.
class StoreSettings {
  /// Unique identifier in local persistence.
  final int? id;

  /// Store display or trade name.
  final String storeName;

  /// Registered corporate name (razão social).
  final String corporateName;

  /// Brazilian tax registration number (CNPJ).
  final String cnpj;

  /// Local file path or asset path to the store logo.
  final String logoPath;

  /// State abbreviation (UF) of the store address.
  final String state;

  /// City name of the store address.
  final String city;

  /// Brazilian postal code (CEP) of the store address.
  final String cep;

  /// Street name of the store address.
  final String street;

  /// Street number of the store address.
  final String number;

  /// Latitude coordinate of the store location.
  final double latitude;

  /// Longitude coordinate of the store location.
  final double longitude;

  /// Creates a [StoreSettings] instance.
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

  /// Serializes these store settings into a database map.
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

  /// Creates a [StoreSettings] from a database map.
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
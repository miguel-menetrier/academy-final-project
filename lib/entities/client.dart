/// Represents a customer entity in the sales system.
class Client {
  /// Unique identifier in local persistence.
  final int? id;

  /// Display or trade name of the client.
  final String name;

  /// Brazilian tax registration number (CNPJ).
  final String cnpj;

  /// Registered corporate name (razão social).
  final String corporateName;

  /// Contact phone number.
  final String? phone;

  /// Contact email address.
  final String? email;

  /// State abbreviation (UF) of the delivery address.
  final String? state;

  /// City name of the delivery address.
  final String? city;

  /// Brazilian postal code (CEP) of the delivery address.
  final String? cep;

  /// Street name of the delivery address.
  final String? street;

  /// Street number of the delivery address.
  final String? number;

  /// Latitude coordinate for delivery routing.
  final double latitude;

  /// Longitude coordinate for delivery routing.
  final double longitude;

  /// Client classification or type.
  final String? type;

  /// Soft-delete flag (`0` for active, `1` for deleted).
  final int isDeleted;

  /// Creates a [Client] instance.
  const Client({
    this.id,
    required this.name,
    required this.cnpj,
    required this.corporateName,
    this.phone,
    this.email,
    this.state,
    this.city,
    this.cep,
    this.street,
    this.number,
    required this.latitude,
    required this.longitude,
    this.type,
    required this.isDeleted,
  });

  /// Serializes this client into a database map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'cnpj': cnpj,
      'corporate_name': corporateName,
      'phone': phone,
      'email': email,
      'state': state,
      'city': city,
      'cep': cep,
      'street': street,
      'number': number,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
      'is_deleted': isDeleted,
    };
  }

  /// Creates a [Client] from a database map.
  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'] as int?,
      name: map['name'] as String,
      cnpj: map['cnpj'] as String,
      corporateName: map['corporate_name'] as String,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      state: map['state'] as String?,
      city: map['city'] as String?,
      cep: map['cep'] as String?,
      street: map['street'] as String?,
      number: map['number'] as String?,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      type: map['type'] as String?,
      isDeleted: map['is_deleted'] as int,
    );
  }
}
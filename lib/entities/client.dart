class Client {
  final int? id;
  final String name;
  final String cnpj;
  final String corporateName;
  final String? phone;
  final String? email;
  final String? state;
  final String? city;
  final String? cep;
  final String? street;
  final String? number;
  final double latitude;
  final double longitude;
  final String? type;
  final int isDeleted;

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

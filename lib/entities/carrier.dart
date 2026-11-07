class Carrier {
  final int? id;
  final String name;
  final String corporateName;
  final String cnpj;
  final String? email;
  final String? phone;
  final double costPerKm;
  final double minimumPrice;
  final int isDeleted;

  const Carrier({
    this.id,
    required this.name,
    required this.corporateName,
    required this.cnpj,
    this.email,
    this.phone,
    required this.costPerKm,
    required this.minimumPrice,
    required this.isDeleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'corporate_name': corporateName,
      'cnpj': cnpj,
      'email': email,
      'phone': phone,
      'cost_per_km': costPerKm,
      'minimum_price': minimumPrice,
      'is_deleted': isDeleted,
    };
  }

  factory Carrier.fromMap(Map<String, dynamic> map) {
    return Carrier(
      id: map['id'] as int?,
      name: map['name'] as String,
      corporateName: map['corporate_name'] as String,
      cnpj: map['cnpj'] as String,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      costPerKm: (map['cost_per_km'] as num).toDouble(),
      minimumPrice: (map['minimum_price'] as num).toDouble(),
      isDeleted: map['is_deleted'] as int,
    );
  }
}

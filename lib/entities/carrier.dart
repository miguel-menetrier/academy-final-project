/// Represents a shipping carrier entity.
class Carrier {
  /// Unique identifier in local persistence.
  final int? id;

  /// Display name of the carrier.
  final String name;

  /// Registered corporate name (razão social).
  final String corporateName;

  /// Brazilian tax registration number (CNPJ).
  final String cnpj;

  /// Contact email address.
  final String? email;

  /// Contact phone number.
  final String? phone;

  /// Shipping rate charged per kilometer.
  final double costPerKm;

  /// Minimum shipping charge applied regardless of distance.
  final double minimumPrice;

  /// Soft-delete flag (`0` for active, `1` for deleted).
  final int isDeleted;

  /// Creates a [Carrier] instance.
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

  /// Serializes this carrier into a database map.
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

  /// Creates a [Carrier] from a database map.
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
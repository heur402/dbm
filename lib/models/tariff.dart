class TariffVersion {
  final String id;
  final int versionNumber;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;

  const TariffVersion({
    required this.id,
    required this.versionNumber,
    this.notes,
    required this.isActive,
    required this.createdAt,
  });

  TariffVersion copyWith({bool? isActive}) => TariffVersion(
    id: id,
    versionNumber: versionNumber,
    notes: notes,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'version_number': versionNumber,
    'notes': notes,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
  };

  factory TariffVersion.fromMap(Map<String, dynamic> map) => TariffVersion(
    id: map['id'],
    versionNumber: map['version_number'],
    notes: map['notes'],
    isActive: map['is_active'] == 1,
    createdAt: DateTime.parse(map['created_at']),
  );
}

class Product {
  final String id;
  final String tariffVersionId;
  final String name;
  final String unit;
  final int pricePerUnit; // stored in RWF integer

  const Product({
    required this.id,
    required this.tariffVersionId,
    required this.name,
    required this.unit,
    required this.pricePerUnit,
  });

  Product copyWith({String? name, String? unit, int? pricePerUnit}) => Product(
    id: id,
    tariffVersionId: tariffVersionId,
    name: name ?? this.name,
    unit: unit ?? this.unit,
    pricePerUnit: pricePerUnit ?? this.pricePerUnit,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'tariff_version_id': tariffVersionId,
    'name': name,
    'unit': unit,
    'price_per_unit': pricePerUnit,
  };

  factory Product.fromMap(Map<String, dynamic> map) => Product(
    id: map['id'],
    tariffVersionId: map['tariff_version_id'],
    name: map['name'],
    unit: map['unit'],
    pricePerUnit: map['price_per_unit'],
  );
}

class RiceTypeModel {
  final int id;
  final String name;
  final int defaultPricePerKg;
  final String? description;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RiceTypeModel({
    required this.id,
    required this.name,
    required this.defaultPricePerKg,
    this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  RiceTypeModel copyWith({
    int? id,
    String? name,
    int? defaultPricePerKg,
    String? description,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RiceTypeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      defaultPricePerKg: defaultPricePerKg ?? this.defaultPricePerKg,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'RiceTypeModel(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RiceTypeModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

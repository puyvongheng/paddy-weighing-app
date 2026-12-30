class BagWeightModel {
  final int id;
  final int sessionId;
  final int bagNumber;
  final double weightKg;
  final DateTime createdAt;

  const BagWeightModel({
    required this.id,
    required this.sessionId,
    required this.bagNumber,
    required this.weightKg,
    required this.createdAt,
  });

  BagWeightModel copyWith({
    int? id,
    int? sessionId,
    int? bagNumber,
    double? weightKg,
    DateTime? createdAt,
  }) {
    return BagWeightModel(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      bagNumber: bagNumber ?? this.bagNumber,
      weightKg: weightKg ?? this.weightKg,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'BagWeightModel(id: $id, bag#$bagNumber, ${weightKg}kg)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BagWeightModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

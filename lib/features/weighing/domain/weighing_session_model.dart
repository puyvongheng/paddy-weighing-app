class WeighingSessionModel {
  final int id;
  final String uuid;
  final int? customerId;
  final int? riceTypeId;
  final int pricePerKg;
  final DateTime date;
  final double weightDeductionKg;
  final double weightDeductionPercent;
  final int additionalCharges;
  final int discount;
  final int amountPaid;
  final double? exchangeRateUsd;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Optional joined fields
  final String? customerName;
  final String? riceTypeName;

  const WeighingSessionModel({
    required this.id,
    required this.uuid,
    this.customerId,
    this.riceTypeId,
    required this.pricePerKg,
    required this.date,
    this.weightDeductionKg = 0.0,
    this.weightDeductionPercent = 0.0,
    this.additionalCharges = 0,
    this.discount = 0,
    this.amountPaid = 0,
    this.exchangeRateUsd,
    this.status = 'draft',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.customerName,
    this.riceTypeName,
  });

  bool get isDraft => status == 'draft';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  WeighingSessionModel copyWith({
    int? id,
    String? uuid,
    int? customerId,
    int? riceTypeId,
    int? pricePerKg,
    DateTime? date,
    double? weightDeductionKg,
    double? weightDeductionPercent,
    int? additionalCharges,
    int? discount,
    int? amountPaid,
    double? exchangeRateUsd,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? customerName,
    String? riceTypeName,
  }) {
    return WeighingSessionModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      customerId: customerId ?? this.customerId,
      riceTypeId: riceTypeId ?? this.riceTypeId,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      date: date ?? this.date,
      weightDeductionKg: weightDeductionKg ?? this.weightDeductionKg,
      weightDeductionPercent: weightDeductionPercent ?? this.weightDeductionPercent,
      additionalCharges: additionalCharges ?? this.additionalCharges,
      discount: discount ?? this.discount,
      amountPaid: amountPaid ?? this.amountPaid,
      exchangeRateUsd: exchangeRateUsd ?? this.exchangeRateUsd,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      customerName: customerName ?? this.customerName,
      riceTypeName: riceTypeName ?? this.riceTypeName,
    );
  }

  @override
  String toString() => 'WeighingSessionModel(id: $id, uuid: $uuid, status: $status)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeighingSessionModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

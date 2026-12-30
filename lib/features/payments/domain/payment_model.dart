class PaymentModel {
  final int id;
  final int sessionId;
  final int amount;
  final DateTime paymentDate;
  final String? notes;
  final DateTime createdAt;

  const PaymentModel({
    required this.id,
    required this.sessionId,
    required this.amount,
    required this.paymentDate,
    this.notes,
    required this.createdAt,
  });

  PaymentModel copyWith({
    int? id,
    int? sessionId,
    int? amount,
    DateTime? paymentDate,
    String? notes,
    DateTime? createdAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'PaymentModel(id: $id, amount: $amount KHR)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

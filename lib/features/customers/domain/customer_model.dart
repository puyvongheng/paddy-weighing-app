class CustomerModel {
  final int id;
  final String name;
  final String? phone;
  final String? address;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CustomerModel({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  CustomerModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? address,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'CustomerModel(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Summary of a customer's transactions
class CustomerTransactionSummary {
  final int customerId;
  final String customerName;
  final int totalSessions;
  final double totalWeightKg;
  final int totalAmountKhr;
  final int totalPaidKhr;
  final int outstandingKhr;

  const CustomerTransactionSummary({
    required this.customerId,
    required this.customerName,
    required this.totalSessions,
    required this.totalWeightKg,
    required this.totalAmountKhr,
    required this.totalPaidKhr,
    required this.outstandingKhr,
  });
}

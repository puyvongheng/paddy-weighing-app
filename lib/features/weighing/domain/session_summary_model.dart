/// Summary calculations for a weighing session.
/// All monetary values in KHR (integer).
/// All weights in kg (double).
class SessionSummaryModel {
  final int totalBags;
  final double grossWeightKg;
  final double weightDeductionKg;
  final double netWeightKg;
  final int pricePerKg;
  final int grossAmountKhr;
  final int discountKhr;
  final int additionalChargesKhr;
  final int finalAmountKhr;
  final int amountPaidKhr;
  final int remainingKhr;

  const SessionSummaryModel({
    required this.totalBags,
    required this.grossWeightKg,
    required this.weightDeductionKg,
    required this.netWeightKg,
    this.pricePerKg = 0,
    required this.grossAmountKhr,
    required this.discountKhr,
    required this.additionalChargesKhr,
    required this.finalAmountKhr,
    required this.amountPaidKhr,
    required this.remainingKhr,
  });

  factory SessionSummaryModel.empty() {
    return const SessionSummaryModel(
      totalBags: 0,
      grossWeightKg: 0.0,
      weightDeductionKg: 0.0,
      netWeightKg: 0.0,
      pricePerKg: 0,
      grossAmountKhr: 0,
      discountKhr: 0,
      additionalChargesKhr: 0,
      finalAmountKhr: 0,
      amountPaidKhr: 0,
      remainingKhr: 0,
    );
  }

  double get deductionKg => weightDeductionKg;
  int get remainingBalanceKhr => remainingKhr;
  double get averageBagWeightKg => totalBags > 0 ? grossWeightKg / totalBags : 0.0;

  bool get isFullyPaid => remainingKhr <= 0;
  bool get isPartiallyPaid => amountPaidKhr > 0 && remainingKhr > 0;
  bool get isUnpaid => amountPaidKhr == 0;

  /// Payment status label in Khmer
  String get paymentStatusKhmer {
    if (isFullyPaid) return 'បង់រួច';
    if (isPartiallyPaid) return 'បង់ខ្លះ';
    return 'មិនទាន់បង់';
  }
}

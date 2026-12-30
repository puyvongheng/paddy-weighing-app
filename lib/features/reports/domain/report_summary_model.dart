/// Summary report for a date range.
class ReportSummaryModel {
  final DateTime startDate;
  final DateTime endDate;
  final int totalSessions;
  final int totalBags;
  final double totalWeightKg;
  final int totalRevenueKhr;
  final int totalPaidKhr;
  final int totalOutstandingKhr;
  final int uniqueCustomers;

  const ReportSummaryModel({
    required this.startDate,
    required this.endDate,
    required this.totalSessions,
    required this.totalBags,
    required this.totalWeightKg,
    required this.totalRevenueKhr,
    required this.totalPaidKhr,
    required this.totalOutstandingKhr,
    required this.uniqueCustomers,
  });

  factory ReportSummaryModel.empty({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return ReportSummaryModel(
      startDate: startDate,
      endDate: endDate,
      totalSessions: 0,
      totalBags: 0,
      totalWeightKg: 0.0,
      totalRevenueKhr: 0,
      totalPaidKhr: 0,
      totalOutstandingKhr: 0,
      uniqueCustomers: 0,
    );
  }
}

/// Report for a specific customer over a date range.
class CustomerReportModel {
  final int customerId;
  final String customerName;
  final int totalSessions;
  final double totalWeightKg;
  final int totalAmountKhr;
  final int totalPaidKhr;
  final int outstandingKhr;

  const CustomerReportModel({
    required this.customerId,
    required this.customerName,
    required this.totalSessions,
    required this.totalWeightKg,
    required this.totalAmountKhr,
    required this.totalPaidKhr,
    required this.outstandingKhr,
  });
}

/// Report for a specific rice type over a date range.
class RiceTypeReportModel {
  final int riceTypeId;
  final String riceTypeName;
  final int totalSessions;
  final double totalWeightKg;
  final int totalRevenueKhr;

  const RiceTypeReportModel({
    required this.riceTypeId,
    required this.riceTypeName,
    required this.totalSessions,
    required this.totalWeightKg,
    required this.totalRevenueKhr,
  });
}

/// Distribution of rice types over a date range.
class RiceTypeDistributionModel {
  final int riceTypeId;
  final String riceTypeName;
  final double totalWeightKg;
  final double percentage;

  const RiceTypeDistributionModel({
    required this.riceTypeId,
    required this.riceTypeName,
    required this.totalWeightKg,
    required this.percentage,
  });
}

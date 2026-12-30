/// A single data point for combined daily trend (bags, weight, revenue).
class DailyTrendModel {
  final DateTime date;
  final int totalBags;
  final double totalWeightKg;
  final int totalRevenueKhr;

  const DailyTrendModel({
    required this.date,
    required this.totalBags,
    required this.totalWeightKg,
    required this.totalRevenueKhr,
  });
}

/// A single data point for daily weight trend.
class DailyWeightTrendModel {
  final DateTime date;
  final double totalWeightKg;

  const DailyWeightTrendModel({
    required this.date,
    required this.totalWeightKg,
  });
}

/// A single data point for daily revenue trend.
class DailyRevenueTrendModel {
  final DateTime date;
  final int totalRevenueKhr;

  const DailyRevenueTrendModel({
    required this.date,
    required this.totalRevenueKhr,
  });
}

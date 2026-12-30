import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../domain/daily_trend_model.dart';
import '../domain/report_summary_model.dart';

class ReportRepository {
  final AppDatabase _db;

  ReportRepository(this._db);

  Future<ReportSummaryModel> getSummary(DateTime start, DateTime end) async {
    final startOfDay = DateTime(start.year, start.month, start.day);
    final endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59);

    final sessionsQuery = _db.select(_db.weighingSessions)
      ..where((t) => t.date.isBetweenValues(startOfDay, endOfDay));
    final sessions = await sessionsQuery.get();

    int totalBags = 0;
    double totalWeight = 0.0;
    int totalRevenue = 0;
    int totalPaid = 0;
    final customerIds = <int>{};

    for (final s in sessions) {
      if (s.customerId != null) customerIds.add(s.customerId!);
      final bags = await (_db.select(_db.bagWeights)..where((t) => t.sessionId.equals(s.id))).get();
      totalBags += bags.length;
      final sessionWeight = bags.fold<double>(0.0, (sum, b) => sum + b.weightKg);
      totalWeight += sessionWeight;

      final netWeight = sessionWeight - s.weightDeductionKg - (sessionWeight * s.weightDeductionPercent / 100);
      final finalAmt = (netWeight * s.pricePerKg).round() + s.additionalCharges - s.discount;
      totalRevenue += finalAmt;
      totalPaid += s.amountPaid;
    }

    return ReportSummaryModel(
      startDate: start,
      endDate: end,
      totalSessions: sessions.length,
      totalBags: totalBags,
      totalWeightKg: totalWeight,
      totalRevenueKhr: totalRevenue,
      totalPaidKhr: totalPaid,
      totalOutstandingKhr: totalRevenue - totalPaid,
      uniqueCustomers: customerIds.length,
    );
  }

  Future<List<DailyTrendModel>> getDailyTrends(DateTime start, DateTime end) async {
    final startOfDay = DateTime(start.year, start.month, start.day);
    final endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59);

    final sessionsQuery = _db.select(_db.weighingSessions)
      ..where((t) => t.date.isBetweenValues(startOfDay, endOfDay))
      ..orderBy([(t) => OrderingTerm.asc(t.date)]);
    final sessions = await sessionsQuery.get();

    final Map<String, (DateTime, int, double, int)> grouped = {};

    for (final s in sessions) {
      final key = '${s.date.year}-${s.date.month.toString().padLeft(2, '0')}-${s.date.day.toString().padLeft(2, '0')}';
      final bags = await (_db.select(_db.bagWeights)..where((t) => t.sessionId.equals(s.id))).get();
      final bagCount = bags.length;
      final sessionWeight = bags.fold<double>(0.0, (sum, b) => sum + b.weightKg);
      final netWeight = sessionWeight - s.weightDeductionKg - (sessionWeight * s.weightDeductionPercent / 100);
      final finalAmt = (netWeight * s.pricePerKg).round() + s.additionalCharges - s.discount;

      if (!grouped.containsKey(key)) {
        grouped[key] = (s.date, bagCount, sessionWeight, finalAmt);
      } else {
        final current = grouped[key]!;
        grouped[key] = (
          current.$1,
          current.$2 + bagCount,
          current.$3 + sessionWeight,
          current.$4 + finalAmt,
        );
      }
    }

    return grouped.values.map((v) {
      return DailyTrendModel(
        date: v.$1,
        totalBags: v.$2,
        totalWeightKg: v.$3,
        totalRevenueKhr: v.$4,
      );
    }).toList();
  }

  Future<List<RiceTypeDistributionModel>> getRiceTypeDistribution(DateTime start, DateTime end) async {
    final startOfDay = DateTime(start.year, start.month, start.day);
    final endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59);

    final sessionsQuery = _db.select(_db.weighingSessions).join([
      leftOuterJoin(_db.riceTypes, _db.riceTypes.id.equalsExp(_db.weighingSessions.riceTypeId)),
    ])..where(_db.weighingSessions.date.isBetweenValues(startOfDay, endOfDay));

    final rows = await sessionsQuery.get();
    final Map<int, (String, double)> weightByType = {};
    double grandTotalWeight = 0.0;

    for (final r in rows) {
      final session = r.readTable(_db.weighingSessions);
      final riceType = r.readTableOrNull(_db.riceTypes);
      final typeId = session.riceTypeId ?? 0;
      final typeName = riceType?.name ?? 'ទូទៅ';

      final bags = await (_db.select(_db.bagWeights)..where((t) => t.sessionId.equals(session.id))).get();
      final sessionWeight = bags.fold<double>(0.0, (sum, b) => sum + b.weightKg);
      grandTotalWeight += sessionWeight;

      if (!weightByType.containsKey(typeId)) {
        weightByType[typeId] = (typeName, sessionWeight);
      } else {
        final current = weightByType[typeId]!;
        weightByType[typeId] = (current.$1, current.$2 + sessionWeight);
      }
    }

    return weightByType.entries.map((e) {
      final weight = e.value.$2;
      final pct = grandTotalWeight > 0 ? (weight / grandTotalWeight) * 100 : 0.0;
      return RiceTypeDistributionModel(
        riceTypeId: e.key,
        riceTypeName: e.value.$1,
        totalWeightKg: weight,
        percentage: pct,
      );
    }).toList();
  }
}


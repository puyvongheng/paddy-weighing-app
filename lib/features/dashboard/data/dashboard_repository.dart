import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../weighing/domain/weighing_session_model.dart';

class DashboardStats {
  final int totalBags;
  final double totalWeightKg;
  final int totalAmountKhr;
  final int totalTransactions;

  const DashboardStats({
    required this.totalBags,
    required this.totalWeightKg,
    required this.totalAmountKhr,
    required this.totalTransactions,
  });
}

class DashboardRepository {
  final AppDatabase _db;

  DashboardRepository(this._db);

  Stream<DashboardStats> watchDashboardStats() {
    final query = _db.select(_db.weighingSessions);

    return query.watch().asyncMap((sessions) async {
      int totalBags = 0;
      double totalWeight = 0.0;
      int totalAmount = 0;

      for (final s in sessions) {
        final bags = await (_db.select(_db.bagWeights)..where((t) => t.sessionId.equals(s.id))).get();
        totalBags += bags.length;
        final sessionWeight = bags.fold<double>(0.0, (sum, b) => sum + b.weightKg);
        totalWeight += sessionWeight;

        final netWeight = sessionWeight - s.weightDeductionKg - (sessionWeight * s.weightDeductionPercent / 100);
        final finalAmt = (netWeight * s.pricePerKg).round() + s.additionalCharges - s.discount;
        totalAmount += finalAmt;
      }

      return DashboardStats(
        totalBags: totalBags,
        totalWeightKg: totalWeight,
        totalAmountKhr: totalAmount,
        totalTransactions: sessions.length,
      );
    });
  }

  Stream<List<WeighingSessionModel>> watchTodaySessions() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final query = _db.select(_db.weighingSessions).join([
      leftOuterJoin(_db.customers, _db.customers.id.equalsExp(_db.weighingSessions.customerId)),
      leftOuterJoin(_db.riceTypes, _db.riceTypes.id.equalsExp(_db.weighingSessions.riceTypeId)),
    ])
      ..where(_db.weighingSessions.date.isBetweenValues(startOfDay, endOfDay))
      ..orderBy([OrderingTerm.desc(_db.weighingSessions.date)]);

    return query.watch().map((rows) {
      return rows.map((r) {
        final session = r.readTable(_db.weighingSessions);
        final customer = r.readTableOrNull(_db.customers);
        final riceType = r.readTableOrNull(_db.riceTypes);
        return WeighingSessionModel(
          id: session.id,
          uuid: session.uuid,
          customerId: session.customerId,
          riceTypeId: session.riceTypeId,
          pricePerKg: session.pricePerKg,
          date: session.date,
          weightDeductionKg: session.weightDeductionKg,
          weightDeductionPercent: session.weightDeductionPercent,
          additionalCharges: session.additionalCharges,
          discount: session.discount,
          amountPaid: session.amountPaid,
          exchangeRateUsd: session.exchangeRateUsd,
          status: session.status,
          notes: session.notes,
          createdAt: session.createdAt,
          updatedAt: session.updatedAt,
          customerName: customer?.name,
          riceTypeName: riceType?.name,
        );
      }).toList();
    });
  }
}


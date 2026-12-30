import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../domain/bag_weight_model.dart';
import '../domain/session_summary_model.dart';
import '../domain/weighing_session_model.dart';

class WeighingRepository {
  final AppDatabase _db;
  static const _uuid = Uuid();

  WeighingRepository(this._db);

  WeighingSessionModel _toSessionModel(
    WeighingSession row, {
    String? customerName,
    String? riceTypeName,
  }) {
    return WeighingSessionModel(
      id: row.id,
      uuid: row.uuid,
      customerId: row.customerId,
      riceTypeId: row.riceTypeId,
      pricePerKg: row.pricePerKg,
      date: row.date,
      weightDeductionKg: row.weightDeductionKg,
      weightDeductionPercent: row.weightDeductionPercent,
      additionalCharges: row.additionalCharges,
      discount: row.discount,
      amountPaid: row.amountPaid,
      exchangeRateUsd: row.exchangeRateUsd,
      status: row.status,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      customerName: customerName,
      riceTypeName: riceTypeName,
    );
  }

  BagWeightModel _toBagModel(BagWeight row) {
    return BagWeightModel(
      id: row.id,
      sessionId: row.sessionId,
      bagNumber: row.bagNumber,
      weightKg: row.weightKg,
      createdAt: row.createdAt,
    );
  }

  Future<int> createSession({
    int? customerId,
    int? riceTypeId,
    required int pricePerKg,
    DateTime? date,
    double weightDeductionKg = 0.0,
    double weightDeductionPercent = 0.0,
    int additionalCharges = 0,
    int discount = 0,
    int amountPaid = 0,
    double? exchangeRateUsd,
    String status = 'draft',
    String? notes,
  }) async {
    final now = DateTime.now();
    return _db.into(_db.weighingSessions).insert(
      WeighingSessionsCompanion.insert(
        uuid: _uuid.v4(),
        customerId: Value(customerId),
        riceTypeId: Value(riceTypeId),
        pricePerKg: pricePerKg,
        date: date ?? now,
        weightDeductionKg: Value(weightDeductionKg),
        weightDeductionPercent: Value(weightDeductionPercent),
        additionalCharges: Value(additionalCharges),
        discount: Value(discount),
        amountPaid: Value(amountPaid),
        exchangeRateUsd: Value(exchangeRateUsd),
        status: Value(status),
        notes: Value(notes),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<bool> updateSession(WeighingSessionModel session) async {
    final updated = await (_db.update(_db.weighingSessions)..where((t) => t.id.equals(session.id)))
        .write(
      WeighingSessionsCompanion(
        customerId: Value(session.customerId),
        riceTypeId: Value(session.riceTypeId),
        pricePerKg: Value(session.pricePerKg),
        date: Value(session.date),
        weightDeductionKg: Value(session.weightDeductionKg),
        weightDeductionPercent: Value(session.weightDeductionPercent),
        additionalCharges: Value(session.additionalCharges),
        discount: Value(session.discount),
        amountPaid: Value(session.amountPaid),
        exchangeRateUsd: Value(session.exchangeRateUsd),
        status: Value(session.status),
        notes: Value(session.notes),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return updated > 0;
  }

  Future<WeighingSessionModel?> getSessionById(int id) async {
    final query = _db.select(_db.weighingSessions).join([
      leftOuterJoin(_db.customers, _db.customers.id.equalsExp(_db.weighingSessions.customerId)),
      leftOuterJoin(_db.riceTypes, _db.riceTypes.id.equalsExp(_db.weighingSessions.riceTypeId)),
    ])..where(_db.weighingSessions.id.equals(id));

    final row = await query.getSingleOrNull();
    if (row == null) return null;

    final session = row.readTable(_db.weighingSessions);
    final customer = row.readTableOrNull(_db.customers);
    final riceType = row.readTableOrNull(_db.riceTypes);

    return _toSessionModel(
      session,
      customerName: customer?.name,
      riceTypeName: riceType?.name,
    );
  }

  Future<bool> deleteSession(int id) async {
    // Delete bag weights first
    await (_db.delete(_db.bagWeights)..where((t) => t.sessionId.equals(id))).go();
    // Delete session
    final deleted = await (_db.delete(_db.weighingSessions)..where((t) => t.id.equals(id))).go();
    return deleted > 0;
  }

  Future<int> addBagWeight(int sessionId, int bagNumber, double weightKg) async {
    return _db.into(_db.bagWeights).insert(
      BagWeightsCompanion.insert(
        sessionId: sessionId,
        bagNumber: bagNumber,
        weightKg: weightKg,
      ),
    );
  }

  Future<bool> updateBagWeight(int id, double weightKg) async {
    final updated = await (_db.update(_db.bagWeights)..where((t) => t.id.equals(id)))
        .write(BagWeightsCompanion(weightKg: Value(weightKg)));
    return updated > 0;
  }

  Future<bool> deleteBagWeight(int id) async {
    final deleted = await (_db.delete(_db.bagWeights)..where((t) => t.id.equals(id))).go();
    return deleted > 0;
  }

  Future<void> replaceSessionBags(int sessionId, List<double> weights) async {
    await (_db.delete(_db.bagWeights)..where((t) => t.sessionId.equals(sessionId))).go();
    for (int i = 0; i < weights.length; i++) {
      await addBagWeight(sessionId, i + 1, weights[i]);
    }
  }

  Future<List<BagWeightModel>> getBagsBySession(int sessionId) async {
    final query = _db.select(_db.bagWeights)
      ..where((t) => t.sessionId.equals(sessionId))
      ..orderBy([(t) => OrderingTerm.asc(t.bagNumber)]);
    final rows = await query.get();
    return rows.map(_toBagModel).toList();
  }

  Stream<List<WeighingSessionModel>> watchAllSessions() {
    final query = _db.select(_db.weighingSessions).join([
      leftOuterJoin(_db.customers, _db.customers.id.equalsExp(_db.weighingSessions.customerId)),
      leftOuterJoin(_db.riceTypes, _db.riceTypes.id.equalsExp(_db.weighingSessions.riceTypeId)),
    ])..orderBy([OrderingTerm.desc(_db.weighingSessions.date)]);

    return query.watch().map((rows) {
      return rows.map((r) {
        final session = r.readTable(_db.weighingSessions);
        final customer = r.readTableOrNull(_db.customers);
        final riceType = r.readTableOrNull(_db.riceTypes);
        return _toSessionModel(
          session,
          customerName: customer?.name,
          riceTypeName: riceType?.name,
        );
      }).toList();
    });
  }

  Future<List<WeighingSessionModel>> getRecentSessions({int limit = 10}) async {
    final query = _db.select(_db.weighingSessions).join([
      leftOuterJoin(_db.customers, _db.customers.id.equalsExp(_db.weighingSessions.customerId)),
      leftOuterJoin(_db.riceTypes, _db.riceTypes.id.equalsExp(_db.weighingSessions.riceTypeId)),
    ])
      ..orderBy([OrderingTerm.desc(_db.weighingSessions.date)])
      ..limit(limit);

    final rows = await query.get();
    return rows.map((r) {
      final session = r.readTable(_db.weighingSessions);
      final customer = r.readTableOrNull(_db.customers);
      final riceType = r.readTableOrNull(_db.riceTypes);
      return _toSessionModel(
        session,
        customerName: customer?.name,
        riceTypeName: riceType?.name,
      );
    }).toList();
  }

  Future<SessionSummaryModel> calculateSessionSummary(int sessionId) async {
    final session = await getSessionById(sessionId);
    if (session == null) {
      return SessionSummaryModel.empty();
    }

    final bags = await getBagsBySession(sessionId);
    final totalBags = bags.length;
    final grossWeight = bags.fold<double>(0.0, (sum, b) => sum + b.weightKg);

    final deductionFromKg = session.weightDeductionKg;
    final deductionFromPercent = grossWeight * (session.weightDeductionPercent / 100);
    final totalDeduction = deductionFromKg + deductionFromPercent;
    final netWeight = (grossWeight - totalDeduction).clamp(0.0, double.infinity);

    final grossAmount = (netWeight * session.pricePerKg).round();
    final finalAmount = (grossAmount + session.additionalCharges - session.discount).clamp(0, 999999999999);
    final remaining = (finalAmount - session.amountPaid).clamp(0, 999999999999);

    return SessionSummaryModel(
      totalBags: totalBags,
      grossWeightKg: grossWeight,
      weightDeductionKg: totalDeduction,
      netWeightKg: netWeight,
      pricePerKg: session.pricePerKg,
      grossAmountKhr: grossAmount,
      additionalChargesKhr: session.additionalCharges,
      discountKhr: session.discount,
      finalAmountKhr: finalAmount,
      amountPaidKhr: session.amountPaid,
      remainingKhr: remaining,
    );
  }
}

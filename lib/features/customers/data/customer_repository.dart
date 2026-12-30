import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../domain/customer_model.dart';

class CustomerRepository {
  final AppDatabase _db;

  CustomerRepository(this._db);

  CustomerModel _toModel(Customer row) {
    return CustomerModel(
      id: row.id,
      name: row.name,
      phone: row.phone,
      address: row.address,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Future<List<CustomerModel>> getAll() async {
    final query = _db.select(_db.customers)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    final rows = await query.get();
    return rows.map(_toModel).toList();
  }

  Stream<List<CustomerModel>> watchAll() {
    final query = _db.select(_db.customers)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toModel).toList());
  }

  Future<CustomerModel?> getById(int id) async {
    final query = _db.select(_db.customers)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? _toModel(row) : null;
  }

  Future<List<CustomerModel>> search(String query) async {
    final q = _db.select(_db.customers)
      ..where((t) => t.name.like('%$query%') | t.phone.like('%$query%'))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    final rows = await q.get();
    return rows.map(_toModel).toList();
  }

  Future<int> insert({
    required String name,
    String? phone,
    String? address,
    String? notes,
  }) async {
    return _db.into(_db.customers).insert(
      CustomersCompanion.insert(
        name: name,
        phone: Value(phone),
        address: Value(address),
        notes: Value(notes),
      ),
    );
  }

  Future<bool> update(CustomerModel customer) async {
    final updated = await (_db.update(_db.customers)..where((t) => t.id.equals(customer.id)))
        .write(
      CustomersCompanion(
        name: Value(customer.name),
        phone: Value(customer.phone),
        address: Value(customer.address),
        notes: Value(customer.notes),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return updated > 0;
  }

  Future<bool> delete(int id) async {
    final deleted = await (_db.delete(_db.customers)..where((t) => t.id.equals(id))).go();
    return deleted > 0;
  }

  Future<CustomerTransactionSummary> getCustomerSummary(int customerId) async {
    final customer = await getById(customerId);
    final sessionsQuery = _db.select(_db.weighingSessions)
      ..where((t) => t.customerId.equals(customerId));
    final sessions = await sessionsQuery.get();

    double totalWeight = 0;
    int totalAmount = 0;
    int totalPaid = 0;

    for (final s in sessions) {
      final bagsQuery = _db.select(_db.bagWeights)..where((t) => t.sessionId.equals(s.id));
      final bags = await bagsQuery.get();
      final sessionWeight = bags.fold<double>(0.0, (sum, b) => sum + b.weightKg);
      totalWeight += sessionWeight;

      final netWeight = sessionWeight - s.weightDeductionKg - (sessionWeight * s.weightDeductionPercent / 100);
      final finalAmt = (netWeight * s.pricePerKg).round() + s.additionalCharges - s.discount;
      totalAmount += finalAmt;
      totalPaid += s.amountPaid;
    }

    return CustomerTransactionSummary(
      customerId: customerId,
      customerName: customer?.name ?? '',
      totalSessions: sessions.length,
      totalWeightKg: totalWeight,
      totalAmountKhr: totalAmount,
      totalPaidKhr: totalPaid,
      outstandingKhr: totalAmount - totalPaid,
    );
  }
}


import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../domain/rice_type_model.dart';

class RiceTypeRepository {
  final AppDatabase _db;

  RiceTypeRepository(this._db);

  RiceTypeModel _toModel(RiceType row) {
    return RiceTypeModel(
      id: row.id,
      name: row.name,
      defaultPricePerKg: row.defaultPricePerKg,
      description: row.description,
      isActive: row.isActive,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Future<List<RiceTypeModel>> getAll() async {
    final query = _db.select(_db.riceTypes)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    final rows = await query.get();
    return rows.map(_toModel).toList();
  }

  Stream<List<RiceTypeModel>> watchAll() {
    final query = _db.select(_db.riceTypes)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toModel).toList());
  }

  Stream<List<RiceTypeModel>> watchActive() {
    final query = _db.select(_db.riceTypes)
      ..where((t) => t.isActive.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toModel).toList());
  }

  Future<RiceTypeModel?> getById(int id) async {
    final query = _db.select(_db.riceTypes)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? _toModel(row) : null;
  }

  Future<int> insert({
    required String name,
    required int defaultPricePerKg,
    String? description,
    bool isActive = true,
  }) async {
    return _db.into(_db.riceTypes).insert(
      RiceTypesCompanion.insert(
        name: name,
        defaultPricePerKg: defaultPricePerKg,
        description: Value(description),
        isActive: Value(isActive),
      ),
    );
  }

  Future<bool> update(RiceTypeModel riceType) async {
    final updated = await (_db.update(_db.riceTypes)..where((t) => t.id.equals(riceType.id)))
        .write(
      RiceTypesCompanion(
        name: Value(riceType.name),
        defaultPricePerKg: Value(riceType.defaultPricePerKg),
        description: Value(riceType.description),
        isActive: Value(riceType.isActive),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return updated > 0;
  }

  Future<bool> toggleActive(int id, bool isActive) async {
    final updated = await (_db.update(_db.riceTypes)..where((t) => t.id.equals(id)))
        .write(
      RiceTypesCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return updated > 0;
  }

  Future<bool> delete(int id) async {
    final deleted = await (_db.delete(_db.riceTypes)..where((t) => t.id.equals(id))).go();
    return deleted > 0;
  }
}


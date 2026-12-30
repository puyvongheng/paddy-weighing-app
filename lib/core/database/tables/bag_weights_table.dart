import 'package:drift/drift.dart';
import 'weighing_sessions_table.dart';

class BagWeights extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(WeighingSessions, #id)();
  IntColumn get bagNumber => integer()();
  RealColumn get weightKg => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

import 'package:drift/drift.dart';
import 'customers_table.dart';
import 'rice_types_table.dart';

class WeighingSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  IntColumn get riceTypeId => integer().nullable().references(RiceTypes, #id)();
  IntColumn get pricePerKg => integer()();
  DateTimeColumn get date => dateTime()();
  RealColumn get weightDeductionKg => real().withDefault(const Constant(0.0))();
  RealColumn get weightDeductionPercent => real().withDefault(const Constant(0.0))();
  IntColumn get additionalCharges => integer().withDefault(const Constant(0))();
  IntColumn get discount => integer().withDefault(const Constant(0))();
  IntColumn get amountPaid => integer().withDefault(const Constant(0))();
  RealColumn get exchangeRateUsd => real().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

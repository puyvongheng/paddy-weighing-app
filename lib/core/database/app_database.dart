import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/customers_table.dart';
import 'tables/rice_types_table.dart';
import 'tables/weighing_sessions_table.dart';
import 'tables/bag_weights_table.dart';
import 'tables/payments_table.dart';
import 'tables/app_settings_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Customers,
  RiceTypes,
  WeighingSessions,
  BagWeights,
  Payments,
  AppSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        // Seed initial rice types
        await into(riceTypes).insert(
          RiceTypesCompanion.insert(
            name: 'ស្រូវសែនក្រអូប',
            defaultPricePerKg: 1300,
            description: const Value('ស្រូវក្រអូបគុណភាពខ្ពស់'),
          ),
        );
        await into(riceTypes).insert(
          RiceTypesCompanion.insert(
            name: 'ស្រូវផ្ការំដួល',
            defaultPricePerKg: 1400,
            description: const Value('ស្រូវពូជផ្ការំដួលល្បីល្បាញ'),
          ),
        );
        await into(riceTypes).insert(
          RiceTypesCompanion.insert(
            name: 'ស្រូវ IR',
            defaultPricePerKg: 1050,
            description: const Value('ស្រូវសាច់ស'),
          ),
        );
        await into(riceTypes).insert(
          RiceTypesCompanion.insert(
            name: 'ស្រូវចម្រុះ',
            defaultPricePerKg: 1100,
            description: const Value('ស្រូវទូទៅ'),
          ),
        );

        // Seed initial customer
        await into(customers).insert(
          CustomersCompanion.insert(
            name: 'សុខ វណ្ណា',
            phone: const Value('012 345 678'),
            address: const Value('ខេត្តបាត់ដំបង'),
          ),
        );
        await into(customers).insert(
          CustomersCompanion.insert(
            name: 'លោក វិចិត្រ',
            phone: const Value('098 765 432'),
            address: const Value('ស្រុកថ្មគោល'),
          ),
        );
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'rice_weight_manager.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}


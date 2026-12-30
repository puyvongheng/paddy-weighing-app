import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';

/// Information about a completed backup
class BackupResult {
  final File dbFile;
  final File jsonFile;
  final int sessionCount;
  final int customerCount;
  final int totalBags;
  final DateTime createdAt;

  BackupResult({
    required this.dbFile,
    required this.jsonFile,
    required this.sessionCount,
    required this.customerCount,
    required this.totalBags,
    required this.createdAt,
  });
}

/// Service dedicated to saving all user data, exports, receipts, and backups
/// into the designated `koyframer` directory on the phone's accessible storage
/// for easy user file-manager access and cloud backup (Google Drive, Cloud Phone, etc.).
class KoyframerStorageService {
  static const String rootFolderName = 'koyframer';

  /// Resolves the most public and accessible `koyframer` directory on the device.
  /// 1. /storage/emulated/0/Download/koyframer (visible in Files / Downloads)
  /// 2. /storage/emulated/0/Documents/koyframer
  /// 3. App External Files / koyframer
  /// 4. App Documents / koyframer (fallback)
  static Future<Directory> getKoyframerRoot() async {
    final candidatePaths = <String>[];

    if (!kIsWeb && Platform.isAndroid) {
      candidatePaths.add('/storage/emulated/0/Download/$rootFolderName');
      candidatePaths.add('/storage/emulated/0/Documents/$rootFolderName');
      candidatePaths.add('/storage/emulated/0/$rootFolderName');
    }

    try {
      final ext = await getExternalStorageDirectory();
      if (ext != null) {
        candidatePaths.add(p.join(ext.path, rootFolderName));
      }
    } catch (_) {}

    try {
      final docs = await getApplicationDocumentsDirectory();
      candidatePaths.add(p.join(docs.path, rootFolderName));
    } catch (_) {}

    for (final path in candidatePaths) {
      try {
        final dir = Directory(path);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
        // Test write probe
        final probe = File(p.join(dir.path, '.write_test'));
        await probe.writeAsString('ok');
        if (await probe.exists()) {
          await probe.delete();
          return dir;
        }
      } catch (_) {
        // Continue to next candidate if permission or write fails
      }
    }

    // Absolute fallback
    try {
      final fallback = await getApplicationDocumentsDirectory();
      final fallbackDir = Directory(p.join(fallback.path, rootFolderName));
      if (!await fallbackDir.exists()) {
        await fallbackDir.create(recursive: true);
      }
      return fallbackDir;
    } catch (_) {
      // In isolated tests where ServicesBinding is not yet bound
      return Directory(p.join(Directory.systemTemp.path, rootFolderName));
    }
  }

  /// Get or create a specific subfolder inside `koyframer`
  /// e.g. 'backups', 'receipts', 'reports', 'land'
  static Future<Directory> getSubfolder(String name) async {
    final root = await getKoyframerRoot();
    final sub = Directory(p.join(root.path, name));
    if (!await sub.exists()) {
      await sub.create(recursive: true);
    }
    return sub;
  }

  /// Creates a complete snapshot backup of the SQLite database and JSON export
  /// directly into `koyframer/backups/`.
  static Future<BackupResult> createBackup(AppDatabase db) async {
    final backupDir = await getSubfolder('backups');
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());

    // 1. Copy active SQLite DB file
    final appDocs = await getApplicationDocumentsDirectory();
    final activeSqlite = File(p.join(appDocs.path, 'rice_weight_manager.sqlite'));
    final targetDbFile = File(p.join(backupDir.path, 'rice_backup_$timestamp.db'));

    if (await activeSqlite.exists()) {
      await activeSqlite.copy(targetDbFile.path);
    } else {
      // If sqlite file not yet flushed, touch file
      await targetDbFile.writeAsString('koyframer_db_snapshot');
    }

    // 2. Query all database data for portable JSON backup
    final sessions = await db.select(db.weighingSessions).get();
    final bags = await db.select(db.bagWeights).get();
    final customers = await db.select(db.customers).get();
    final riceTypes = await db.select(db.riceTypes).get();
    final payments = await db.select(db.payments).get();

    final jsonPayload = {
      'app': 'Rice Weight Manager (កត់ត្រាថ្លឹងស្រូវ)',
      'generator': 'koyframer Backup System',
      'version': '1.0.0',
      'backup_timestamp': DateTime.now().toIso8601String(),
      'summary': {
        'total_sessions': sessions.length,
        'total_bags': bags.length,
        'total_customers': customers.length,
        'total_rice_types': riceTypes.length,
      },
      'data': {
        'customers': customers.map((c) => {
          'id': c.id,
          'name': c.name,
          'phone': c.phone,
          'address': c.address,
        }).toList(),
        'rice_types': riceTypes.map((r) => {
          'id': r.id,
          'name': r.name,
          'default_price': r.defaultPricePerKg,
          'description': r.description,
        }).toList(),
        'sessions': sessions.map((s) => {
          'id': s.id,
          'uuid': s.uuid,
          'customer_id': s.customerId,
          'rice_type_id': s.riceTypeId,
          'price_per_kg': s.pricePerKg,
          'date': s.date.toIso8601String(),
          'weight_deduction_kg': s.weightDeductionKg,
          'weight_deduction_percent': s.weightDeductionPercent,
          'additional_charges': s.additionalCharges,
          'discount': s.discount,
          'amount_paid': s.amountPaid,
          'exchange_rate_usd': s.exchangeRateUsd,
          'status': s.status,
          'notes': s.notes,
          'created_at': s.createdAt.toIso8601String(),
          'updated_at': s.updatedAt.toIso8601String(),
        }).toList(),
        'bag_weights': bags.map((b) => {
          'id': b.id,
          'session_id': b.sessionId,
          'bag_number': b.bagNumber,
          'weight_kg': b.weightKg,
          'created_at': b.createdAt.toIso8601String(),
        }).toList(),
        'payments': payments.map((p) => {
          'id': p.id,
          'session_id': p.sessionId,
          'amount': p.amount,
          'payment_date': p.paymentDate.toIso8601String(),
          'notes': p.notes,
          'created_at': p.createdAt.toIso8601String(),
        }).toList(),
      },
    };

    final targetJsonFile = File(p.join(backupDir.path, 'rice_backup_$timestamp.json'));
    const encoder = JsonEncoder.withIndent('  ');
    await targetJsonFile.writeAsString(encoder.convert(jsonPayload));

    return BackupResult(
      dbFile: targetDbFile,
      jsonFile: targetJsonFile,
      sessionCount: sessions.length,
      customerCount: customers.length,
      totalBags: bags.length,
      createdAt: DateTime.now(),
    );
  }

  /// List all backup files in `koyframer/backups/` sorted newest first
  static Future<List<File>> listBackups() async {
    final dir = await getSubfolder('backups');
    if (!await dir.exists()) return [];

    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) {
          final ext = p.extension(f.path).toLowerCase();
          return ext == '.db' || ext == '.sqlite' || ext == '.json';
        })
        .toList();

    files.sort((a, b) {
      try {
        return b.lastModifiedSync().compareTo(a.lastModifiedSync());
      } catch (_) {
        return 0;
      }
    });

    return files;
  }

  /// Restore database from a backup file (.json or .db/.sqlite)
  static Future<bool> restoreFromBackup(File backupFile, AppDatabase db) async {
    final ext = p.extension(backupFile.path).toLowerCase();

    if (ext == '.json') {
      try {
        final content = await backupFile.readAsString();
        final Map<String, dynamic> root = jsonDecode(content);
        final data = root['data'] as Map<String, dynamic>?;

        if (data == null) return false;

        await db.transaction(() async {
          // Clear current operational data
          await db.delete(db.payments).go();
          await db.delete(db.bagWeights).go();
          await db.delete(db.weighingSessions).go();

          // Restore customers if present
          if (data['customers'] is List) {
            for (final c in (data['customers'] as List)) {
              final map = c as Map<String, dynamic>;
              await db.into(db.customers).insertOnConflictUpdate(
                CustomersCompanion(
                  id: Value(map['id'] as int),
                  name: Value(map['name'] as String),
                  phone: Value(map['phone'] as String?),
                  address: Value(map['address'] as String?),
                ),
              );
            }
          }

          // Restore rice types
          if (data['rice_types'] is List) {
            for (final r in (data['rice_types'] as List)) {
              final map = r as Map<String, dynamic>;
              await db.into(db.riceTypes).insertOnConflictUpdate(
                RiceTypesCompanion(
                  id: Value(map['id'] as int),
                  name: Value(map['name'] as String),
                  defaultPricePerKg: Value(map['default_price'] as int? ?? 1200),
                  description: Value(map['description'] as String?),
                ),
              );
            }
          }

          // Restore sessions
          if (data['sessions'] is List) {
            for (final s in (data['sessions'] as List)) {
              final map = s as Map<String, dynamic>;
              await db.into(db.weighingSessions).insert(
                WeighingSessionsCompanion(
                  id: Value(map['id'] as int),
                  uuid: Value(map['uuid'] as String? ?? 'UUID_${map['id']}'),
                  customerId: Value(map['customer_id'] as int?),
                  riceTypeId: Value(map['rice_type_id'] as int?),
                  pricePerKg: Value(map['price_per_kg'] as int? ?? 1200),
                  date: Value(DateTime.parse(map['date'] as String)),
                  weightDeductionKg: Value((map['weight_deduction_kg'] as num?)?.toDouble() ?? 0.0),
                  weightDeductionPercent: Value((map['weight_deduction_percent'] as num?)?.toDouble() ?? 0.0),
                  additionalCharges: Value(map['additional_charges'] as int? ?? 0),
                  discount: Value(map['discount'] as int? ?? 0),
                  amountPaid: Value(map['amount_paid'] as int? ?? 0),
                  exchangeRateUsd: Value((map['exchange_rate_usd'] as num?)?.toDouble()),
                  status: Value(map['status'] as String? ?? 'completed'),
                  notes: Value(map['notes'] as String?),
                  createdAt: Value(map['created_at'] != null ? DateTime.parse(map['created_at'] as String) : DateTime.now()),
                  updatedAt: Value(map['updated_at'] != null ? DateTime.parse(map['updated_at'] as String) : DateTime.now()),
                ),
              );
            }
          }

          // Restore bag weights
          if (data['bag_weights'] is List) {
            for (final b in (data['bag_weights'] as List)) {
              final map = b as Map<String, dynamic>;
              await db.into(db.bagWeights).insert(
                BagWeightsCompanion(
                  id: Value(map['id'] as int),
                  sessionId: Value(map['session_id'] as int),
                  bagNumber: Value(map['bag_number'] as int),
                  weightKg: Value((map['weight_kg'] as num).toDouble()),
                  createdAt: Value(map['created_at'] != null ? DateTime.parse(map['created_at'] as String) : DateTime.now()),
                ),
              );
            }
          }

          // Restore payments
          if (data['payments'] is List) {
            for (final pItem in (data['payments'] as List)) {
              final map = pItem as Map<String, dynamic>;
              await db.into(db.payments).insert(
                PaymentsCompanion(
                  id: Value(map['id'] as int),
                  sessionId: Value(map['session_id'] as int),
                  amount: Value(map['amount'] as int),
                  paymentDate: Value(DateTime.parse(map['payment_date'] as String)),
                  notes: Value(map['notes'] as String?),
                  createdAt: Value(map['created_at'] != null ? DateTime.parse(map['created_at'] as String) : DateTime.now()),
                ),
              );
            }
          }
        });

        return true;
      } catch (e) {
        debugPrint('JSON restore error: $e');
        return false;
      }
    } else if (ext == '.db' || ext == '.sqlite') {
      try {
        final appDocs = await getApplicationDocumentsDirectory();
        final activeSqlite = File(p.join(appDocs.path, 'rice_weight_manager.sqlite'));
        await backupFile.copy(activeSqlite.path);
        return true;
      } catch (e) {
        debugPrint('SQLite restore error: $e');
        return false;
      }
    }

    return false;
  }

  /// Save PDF receipt to `koyframer/receipts/`
  static Future<File> saveReceiptPdf(List<int> bytes, String receiptNum) async {
    final receiptsDir = await getSubfolder('receipts');
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File(p.join(receiptsDir.path, 'receipt_${receiptNum}_$timestamp.pdf'));
    await file.writeAsBytes(bytes);
    return file;
  }

  /// Save Excel report to `koyframer/reports/`
  static Future<File> saveReportExcel(List<int> bytes, String reportName) async {
    final reportsDir = await getSubfolder('reports');
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File(p.join(reportsDir.path, 'report_${reportName}_$timestamp.xlsx'));
    await file.writeAsBytes(bytes);
    return file;
  }

  /// Save Land KML or GPX to `koyframer/land/`
  static Future<File> saveLandFile(String content, String fieldName, String extension) async {
    final landDir = await getSubfolder('land');
    final sanitized = fieldName.replaceAll(RegExp(r'[^\w\s\u1780-\u17FF]+'), '_').trim();
    final timestamp = DateFormat('yyyyMMdd').format(DateTime.now());
    final file = File(p.join(landDir.path, 'land_${sanitized}_$timestamp.$extension'));
    await file.writeAsString(content);
    return file;
  }

  /// Shares a file using system share dialog (Google Drive, Cloud Phone, Telegram, etc.)
  static Future<void> shareFile(File file, {String? subject}) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: subject ?? 'koyframer Data Backup',
      text: 'ទិន្នន័យបម្រុងទុកពីកម្មវិធីកត់ត្រាថ្លឹងស្រូវ (koyframer)',
    );
  }

  /// Save Draft Weighing Session to `koyframer/drafts/current_weighing_session.json`
  /// Ensures real-time data safety so closing the app never loses recorded bags.
  static Future<File> saveDraftSessionJson(Map<String, dynamic> draftData) async {
    final draftsDir = await getSubfolder('drafts');
    final targetFile = File(p.join(draftsDir.path, 'current_weighing_session.json'));
    final tempFile = File(p.join(draftsDir.path, 'current_weighing_session.json.tmp'));
    const encoder = JsonEncoder.withIndent('  ');
    final jsonStr = encoder.convert(draftData);
    await tempFile.writeAsString(jsonStr, flush: true);
    try {
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempFile.rename(targetFile.path);
      return targetFile;
    } catch (_) {
      // In case atomic rename fails on some file systems, write directly
      await targetFile.writeAsString(jsonStr, flush: true);
      return targetFile;
    }
  }

  /// Load Draft Weighing Session from `koyframer/drafts/current_weighing_session.json`
  static Future<Map<String, dynamic>?> loadDraftSessionJson() async {
    try {
      final draftsDir = await getSubfolder('drafts');
      final file = File(p.join(draftsDir.path, 'current_weighing_session.json'));
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.trim().isNotEmpty) {
          final decoded = jsonDecode(content);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading draft session: $e');
    }
    return null;
  }

  /// Clear the draft file when session is finished or intentionally reset
  static Future<void> clearDraftSession() async {
    try {
      final draftsDir = await getSubfolder('drafts');
      final file = File(p.join(draftsDir.path, 'current_weighing_session.json'));
      if (await file.exists()) {
        await file.delete();
      }
      final tempFile = File(p.join(draftsDir.path, 'current_weighing_session.json.tmp'));
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (e) {
      debugPrint('Error clearing draft session: $e');
    }
  }

  /// Count files in each subfolder of `koyframer`
  static Future<Map<String, int>> getStats() async {
    final root = await getKoyframerRoot();
    final stats = <String, int>{
      'backups': 0,
      'receipts': 0,
      'reports': 0,
      'land': 0,
    };

    for (final folder in stats.keys.toList()) {
      final sub = Directory(p.join(root.path, folder));
      if (await sub.exists()) {
        final count = sub.listSync().whereType<File>().length;
        stats[folder] = count;
      }
    }

    return stats;
  }
}

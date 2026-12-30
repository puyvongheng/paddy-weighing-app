import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import 'keypad_layout.dart';

final keypadLayoutProvider = StateNotifierProvider<KeypadLayoutNotifier, KeypadLayout>((ref) {
  final db = ref.watch(databaseProvider);
  return KeypadLayoutNotifier(db);
});

class KeypadLayoutNotifier extends StateNotifier<KeypadLayout> {
  final AppDatabase _db;
  static const String _settingsKey = 'keypad_layout';

  KeypadLayoutNotifier(this._db) : super(KeypadLayout.calculator) {
    _loadKeypadLayout();
  }

  Future<void> _loadKeypadLayout() async {
    try {
      final rows = await _db.customSelect(
        'SELECT value FROM app_settings WHERE key = ?',
        variables: [Variable.withString(_settingsKey)],
      ).get();

      if (rows.isNotEmpty) {
        final val = rows.first.data['value'] as String?;
        state = KeypadLayout.fromStorageString(val);
      }
    } catch (_) {}
  }

  Future<void> setKeypadLayout(KeypadLayout layout) async {
    state = layout;
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS app_settings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          key TEXT NOT NULL UNIQUE,
          value TEXT NOT NULL
        );
      ''');

      await _db.customInsert(
        'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
        variables: [
          Variable.withString(_settingsKey),
          Variable.withString(layout.toStorageString()),
        ],
      );
    } catch (_) {}
  }

  void toggleLayout() {
    if (state == KeypadLayout.calculator) {
      setKeypadLayout(KeypadLayout.phone);
    } else {
      setKeypadLayout(KeypadLayout.calculator);
    }
  }
}


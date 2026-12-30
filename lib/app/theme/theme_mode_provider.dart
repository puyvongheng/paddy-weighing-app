import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final db = ref.watch(databaseProvider);
  return ThemeModeNotifier(db);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final AppDatabase _db;
  static const String _settingsKey = 'app_theme_mode';

  ThemeModeNotifier(this._db) : super(ThemeMode.light) {
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    try {
      final rows = await _db.customSelect(
        'SELECT value FROM app_settings WHERE key = ?',
        variables: [Variable.withString(_settingsKey)],
      ).get();

      if (rows.isNotEmpty) {
        final val = rows.first.data['value'] as String?;
        if (val == 'dark') {
          state = ThemeMode.dark;
        } else if (val == 'system') {
          state = ThemeMode.system;
        } else {
          state = ThemeMode.light;
        }
      }
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final valStr = mode == ThemeMode.dark
        ? 'dark'
        : (mode == ThemeMode.system ? 'system' : 'light');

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
          Variable.withString(valStr),
        ],
      );
    } catch (_) {}
  }

  void toggleTheme() {
    if (state == ThemeMode.dark) {
      setThemeMode(ThemeMode.light);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }
}


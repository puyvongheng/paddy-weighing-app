import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';

/// User preferences for tactile vibration and click sound feedback.
class FeedbackSettings {
  final bool soundEnabled;
  final bool vibrationEnabled;

  const FeedbackSettings({
    this.soundEnabled = true,
    this.vibrationEnabled = true,
  });

  FeedbackSettings copyWith({
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) {
    return FeedbackSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    );
  }
}

final feedbackSettingsProvider =
    StateNotifierProvider<FeedbackSettingsNotifier, FeedbackSettings>((ref) {
  final db = ref.watch(databaseProvider);
  return FeedbackSettingsNotifier(db);
});

class FeedbackSettingsNotifier extends StateNotifier<FeedbackSettings> {
  final AppDatabase _db;
  static const String _soundKey = 'feedback_sound_enabled';
  static const String _vibrationKey = 'feedback_vibration_enabled';

  FeedbackSettingsNotifier(this._db) : super(const FeedbackSettings()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _db.customSelect(
        'SELECT key, value FROM app_settings WHERE key IN (?, ?)',
        variables: [
          Variable.withString(_soundKey),
          Variable.withString(_vibrationKey),
        ],
      ).get();

      bool sound = state.soundEnabled;
      bool vibration = state.vibrationEnabled;
      for (final row in rows) {
        final key = row.data['key'] as String?;
        final val = row.data['value'] as String?;
        if (key == _soundKey && val != null) sound = val == 'true';
        if (key == _vibrationKey && val != null) vibration = val == 'true';
      }
      state = FeedbackSettings(soundEnabled: sound, vibrationEnabled: vibration);
    } catch (_) {}
  }

  Future<void> setSoundEnabled(bool enabled) async {
    state = state.copyWith(soundEnabled: enabled);
    await _saveSetting(_soundKey, enabled ? 'true' : 'false');
    if (enabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    state = state.copyWith(vibrationEnabled: enabled);
    await _saveSetting(_vibrationKey, enabled ? 'true' : 'false');
    if (enabled) {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _saveSetting(String key, String value) async {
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
          Variable.withString(key),
          Variable.withString(value),
        ],
      );
    } catch (_) {}
  }

  void playTap() {
    if (state.soundEnabled) SystemSound.play(SystemSoundType.click);
    if (state.vibrationEnabled) HapticFeedback.lightImpact();
  }

  void playClear() {
    if (state.soundEnabled) SystemSound.play(SystemSoundType.click);
    if (state.vibrationEnabled) HapticFeedback.mediumImpact();
  }

  void playSuccess() {
    if (state.soundEnabled) SystemSound.play(SystemSoundType.click);
    if (state.vibrationEnabled) HapticFeedback.heavyImpact();
  }

  void playError() {
    if (state.vibrationEnabled) HapticFeedback.vibrate();
  }
}

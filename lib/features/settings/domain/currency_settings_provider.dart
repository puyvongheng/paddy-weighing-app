import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_provider.dart';
import 'currency_settings.dart';

final currencySettingsProvider =
    StateNotifierProvider<CurrencySettingsNotifier, CurrencySettings>((ref) {
  final db = ref.watch(databaseProvider);
  return CurrencySettingsNotifier(db);
});

class CurrencySettingsNotifier extends StateNotifier<CurrencySettings> {
  final AppDatabase _db;
  static const String _currencyKey = 'app_currency';
  static const String _exchangeRateKey = 'exchange_rate_usd';

  CurrencySettingsNotifier(this._db) : super(const CurrencySettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final rows = await _db.customSelect(
        'SELECT key, value FROM app_settings WHERE key IN (?, ?)',
        variables: [
          Variable.withString(_currencyKey),
          Variable.withString(_exchangeRateKey),
        ],
      ).get();

      AppCurrency loadedCurrency = state.currency;
      double loadedExchangeRate = state.exchangeRate;

      for (final row in rows) {
        final key = row.data['key'] as String?;
        final val = row.data['value'] as String?;
        if (key == _currencyKey && val != null) {
          loadedCurrency = AppCurrency.fromStorageString(val);
        } else if (key == _exchangeRateKey && val != null) {
          final parsed = double.tryParse(val);
          if (parsed != null && parsed > 0) {
            loadedExchangeRate = parsed;
          }
        }
      }

      state = CurrencySettings(
        currency: loadedCurrency,
        exchangeRate: loadedExchangeRate,
      );
    } catch (_) {}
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

  Future<void> setCurrency(AppCurrency currency) async {
    state = state.copyWith(currency: currency);
    await _saveSetting(_currencyKey, currency.toStorageString());
  }

  Future<void> setExchangeRate(double exchangeRate) async {
    if (exchangeRate <= 0) return;
    state = state.copyWith(exchangeRate: exchangeRate);
    await _saveSetting(_exchangeRateKey, exchangeRate.toString());
  }

  Future<void> updateSettings({AppCurrency? currency, double? exchangeRate}) async {
    if (currency != null) {
      await setCurrency(currency);
    }
    if (exchangeRate != null && exchangeRate > 0) {
      await setExchangeRate(exchangeRate);
    }
  }
}

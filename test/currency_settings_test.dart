import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rice_weight_manager/core/utils/currency_formatter.dart';
import 'package:rice_weight_manager/features/settings/domain/currency_settings.dart';
import 'package:rice_weight_manager/features/settings/presentation/screens/settings_screen.dart';

void main() {
  group('CurrencyFormatter Exchange Rate Tests', () {
    test('khrToUsd converts correctly at 4,100 rate', () {
      final usd = CurrencyFormatter.khrToUsd(410000, 4100.0);
      expect(usd, closeTo(100.0, 0.001));

      final zeroRate = CurrencyFormatter.khrToUsd(410000, 0);
      expect(zeroRate, 0.0);
    });

    test('usdToKhr converts correctly at 4,100 rate', () {
      final khr = CurrencyFormatter.usdToKhr(100.0, 4100.0);
      expect(khr, 410000);
    });

    test('formatDualKhrUsd formats properly', () {
      final dual = CurrencyFormatter.formatDualKhrUsd(4100000, 4100.0);
      expect(dual, '4,100,000៛ (\$1,000.00)');
    });

    test('formatExchangeRate formats correctly', () {
      expect(CurrencyFormatter.formatExchangeRate(4100.0), '1\$ = 4,100៛');
      expect(CurrencyFormatter.formatExchangeRate(4000.0), '1\$ = 4,000៛');
    });
  });

  group('CurrencySettings Model Tests', () {
    test('AppCurrency fromStorageString & toStorageString', () {
      expect(AppCurrency.fromStorageString('USD'), AppCurrency.usd);
      expect(AppCurrency.fromStorageString('DUAL'), AppCurrency.dual);
      expect(AppCurrency.fromStorageString('KHR'), AppCurrency.khr);
      expect(AppCurrency.fromStorageString(null), AppCurrency.khr);

      expect(AppCurrency.usd.toStorageString(), 'USD');
      expect(AppCurrency.dual.toStorageString(), 'DUAL');
      expect(AppCurrency.khr.toStorageString(), 'KHR');
    });

    test('CurrencySettings formats KHR amount based on active currency', () {
      const khrSettings = CurrencySettings(currency: AppCurrency.khr, exchangeRate: 4100.0);
      expect(khrSettings.formatKhrAmount(410000), '410,000៛');

      const usdSettings = CurrencySettings(currency: AppCurrency.usd, exchangeRate: 4100.0);
      expect(usdSettings.formatKhrAmount(410000), '\$100.00');

      const dualSettings = CurrencySettings(currency: AppCurrency.dual, exchangeRate: 4100.0);
      expect(dualSettings.formatKhrAmount(410000), '410,000៛ (\$100.00)');
    });

    test('CurrencySettings toUsd and toKhr conversion', () {
      const settings = CurrencySettings(currency: AppCurrency.khr, exchangeRate: 4100.0);
      expect(settings.toUsd(820000), closeTo(200.0, 0.001));
      expect(settings.toKhr(200.0), 820000);
    });
  });

  group('SettingsScreen Currency Widget Tests', () {
    testWidgets('renders currency and exchange rate options in settings screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('តម្លៃលំនាំដើម & រូបិយប័ណ្ណ'), findsOneWidget);
      expect(find.text('រូបិយប័ណ្ណបង្ហាញ'), findsOneWidget);
      expect(find.text('អត្រាប្តូរប្រាក់ (Exchange Rate)'), findsOneWidget);
    });
  });
}

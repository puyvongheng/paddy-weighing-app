import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rice_weight_manager/features/settings/domain/keypad_layout.dart';
import 'package:rice_weight_manager/features/settings/domain/keypad_layout_provider.dart';
import 'package:rice_weight_manager/features/settings/presentation/screens/settings_screen.dart';
import 'package:rice_weight_manager/features/weighing/presentation/screens/fast_weighing_keypad_screen.dart';

void main() {
  group('KeypadLayout Model Tests', () {
    test('default toStorageString and fromStorageString conversion', () {
      expect(KeypadLayout.calculator.toStorageString(), 'calculator');
      expect(KeypadLayout.phone.toStorageString(), 'phone');
      expect(KeypadLayout.systemKeyboard.toStorageString(), 'system_keyboard');

      expect(KeypadLayout.fromStorageString('phone'), KeypadLayout.phone);
      expect(KeypadLayout.fromStorageString('system_keyboard'), KeypadLayout.systemKeyboard);
      expect(KeypadLayout.fromStorageString('calculator'), KeypadLayout.calculator);
      expect(KeypadLayout.fromStorageString(null), KeypadLayout.calculator);
      expect(KeypadLayout.fromStorageString('unknown'), KeypadLayout.calculator);
    });

    test('label and subtitle getters', () {
      expect(KeypadLayout.calculator.label.contains('7 8 9'), isTrue);
      expect(KeypadLayout.phone.label.contains('1 2 3'), isTrue);
      expect(KeypadLayout.systemKeyboard.label.contains('System Keyboard'), isTrue);
    });
  });

  group('SettingsScreen Keypad Option Widget Tests', () {
    testWidgets('renders keypad layout options in settings screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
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

      expect(find.text('ទម្រង់គ្រាប់ចុចលេខថ្លឹងស្រូវ (Keypad Layout)'), findsOneWidget);
      expect(find.text('ម៉ាស៊ីនគិតលេខ (7 8 9 / 4 5 6 / 1 2 3)'), findsOneWidget);
      expect(find.text('ទូរស័ព្ទដៃ / ATM (1 2 3 / 4 5 6 / 7 8 9)'), findsOneWidget);
      expect(find.text('ក្តារចុចទូរស័ព្ទផ្ទាល់ (System Keyboard)'), findsOneWidget);
      expect(find.text('សំឡេង & រំញ័រ (Sound & Vibration)'), findsOneWidget);
      expect(find.text('សំឡេងចុច (Sound)'), findsOneWidget);
      expect(find.text('រំញ័រពេលចុច (Vibration)'), findsOneWidget);
    });
  });

  group('FastWeighingKeypadScreen Keypad Layout Tests', () {
    testWidgets('renders system keyboard input when KeypadLayout.systemKeyboard is active', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(keypadLayoutProvider.notifier).setKeypadLayout(KeypadLayout.systemKeyboard);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: FastWeighingKeypadScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), '52.5');
      await tester.tap(find.text('បញ្ចូល (សរុប 1 បាវ)'));
      await tester.pumpAndSettle();

      expect(find.text('#1: 52.5 kg'), findsOneWidget);
    });
    testWidgets('renders keypad with keys in portrait', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FastWeighingKeypadScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check key 7, 8, 9, 4, 5, 6, 1, 2, 3, 00, .
      expect(find.text('7'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('00'), findsOneWidget);
      expect(find.text('.'), findsOneWidget);
    });
  });
}

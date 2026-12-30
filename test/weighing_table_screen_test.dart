import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rice_weight_manager/features/weighing/domain/weighing_providers.dart';
import 'package:rice_weight_manager/features/weighing/presentation/screens/weighing_table_screen.dart';
import 'package:rice_weight_manager/features/weighing/presentation/widgets/bag_weight_table.dart';

void main() {
  testWidgets('WeighingTableScreen renders empty state correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: WeighingTableScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('តារាងកត់ត្រាស្រូវ'), findsOneWidget);
    expect(find.text('បន្ថែមបាវ'), findsOneWidget);
    expect(find.text('សម្អាត'), findsOneWidget);
    expect(find.text('មិនទាន់មានទិន្នន័យថ្លឹងនៅឡើយទេ'), findsOneWidget);
  });

  testWidgets('WeighingTableScreen sorts bags descending by default and toggles correctly', (WidgetTester tester) async {
    final container = ProviderContainer();
    final notifier = container.read(weighingControllerProvider.notifier);

    notifier.addBagWeight(50.0); // Bag #1
    notifier.addBagWeight(60.0); // Bag #2
    notifier.addBagWeight(70.0); // Bag #3

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: WeighingTableScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Default is descending (newest on top): #3 should be rendered first
    final tableFinder = find.byType(BagWeightTable);
    final bag3Finder = find.descendant(of: tableFinder, matching: find.text('#3'));
    final bag1Finder = find.descendant(of: tableFinder, matching: find.text('#1'));
    expect(bag3Finder, findsOneWidget);
    expect(bag1Finder, findsOneWidget);

    final bag3Top = tester.getTopLeft(bag3Finder).dy;
    final bag1Top = tester.getTopLeft(bag1Finder).dy;
    // In descending order, #3 is above #1 (smaller Y coordinate)
    expect(bag3Top < bag1Top, isTrue, reason: 'Bag #3 should be above Bag #1 in default descending sort');

    // Tap the Sort toggle button in AppBar
    final sortButton = find.byTooltip('តម្រៀប: ថ្មីទៅចាស់ (#3 → #1)');
    expect(sortButton, findsOneWidget);
    await tester.tap(sortButton);
    await tester.pumpAndSettle();

    // Now it should be ascending: #1 on top
    final bag3TopAsc = tester.getTopLeft(bag3Finder).dy;
    final bag1TopAsc = tester.getTopLeft(bag1Finder).dy;
    expect(bag1TopAsc < bag3TopAsc, isTrue, reason: 'Bag #1 should be above Bag #3 in ascending sort');

    // Tap header "ល.រ" to toggle back to descending
    final headerNo = find.text('ល.រ');
    expect(headerNo, findsOneWidget);
    await tester.tap(headerNo);
    await tester.pumpAndSettle();

    // Now it should be descending again: #3 on top
    final bag3TopDesc2 = tester.getTopLeft(bag3Finder).dy;
    final bag1TopDesc2 = tester.getTopLeft(bag1Finder).dy;
    expect(bag3TopDesc2 < bag1TopDesc2, isTrue, reason: 'Bag #3 should be above Bag #1 after toggling back');
  });

  testWidgets('WeighingTableScreen sorts by weight kg and toggles chart graphics', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    final notifier = container.read(weighingControllerProvider.notifier);

    notifier.addBagWeight(50.0); // #1
    notifier.addBagWeight(80.0); // #2 (heaviest)
    notifier.addBagWeight(60.0); // #3

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: WeighingTableScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tableFinder = find.byType(BagWeightTable);

    // Tap "ទម្ងន់ kg" chip to sort by weight descending (heaviest #2 on top)
    await tester.tap(find.text('ទម្ងន់ kg'));
    await tester.pumpAndSettle();

    final bag2Y = tester.getTopLeft(find.descendant(of: tableFinder, matching: find.text('#2'))).dy;
    final bag3Y = tester.getTopLeft(find.descendant(of: tableFinder, matching: find.text('#3'))).dy;
    final bag1Y = tester.getTopLeft(find.descendant(of: tableFinder, matching: find.text('#1'))).dy;
    expect(bag2Y < bag3Y && bag3Y < bag1Y, isTrue, reason: 'Heaviest bag #2 (80kg) should be first');

    // Tap "ទម្ងន់ kg (ធ្ងន់↓)" to toggle to lightest-first (#1 on top)
    await tester.tap(find.text('ទម្ងន់ kg (ធ្ងន់↓)'));
    await tester.pumpAndSettle();

    final bag1AscY = tester.getTopLeft(find.descendant(of: tableFinder, matching: find.text('#1'))).dy;
    final bag2AscY = tester.getTopLeft(find.descendant(of: tableFinder, matching: find.text('#2'))).dy;
    expect(bag1AscY < bag2AscY, isTrue, reason: 'Lightest bag #1 (50kg) should be first');

    // Toggle Chart Graphics panel on mobile portrait
    await tester.tap(find.text('ក្រាហ្វិក'));
    await tester.pumpAndSettle();
    expect(find.text('ក្រាហ្វិកទម្ងន់បាវ (3 បាវ)'), findsOneWidget);
    expect(find.text('មធ្យម'), findsOneWidget);
  });
}

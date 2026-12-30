// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rice_weight_manager/features/weighing/domain/weighing_providers.dart';
import 'package:rice_weight_manager/features/weighing/presentation/screens/weighing_table_screen.dart';

void main() {
  testWidgets('Debug WeighingTableScreen exact render tree and heights',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio =
        3.0; // Exact match to user phone: 480dpi / 160 = 3.0!

    final container = ProviderContainer();
    final notifier = container.read(weighingControllerProvider.notifier);

    for (int i = 0; i < 55; i++) {
      notifier.addBagWeight(55.0);
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: WeighingTableScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final scaffold = tester.getRect(find.byType(Scaffold));
    print('Scaffold Rect: $scaffold');

    final table = tester.getRect(find.byType(WeighingTableScreen));
    print('WeighingTableScreen Rect: $table');

    final list = tester.getRect(find.byType(ListView));
    print('ListView Rect: $list');

    final summary = tester.getRect(find.text('ចំនួនបាវ'));
    print('Summary Rect: $summary');

    final clearBtn = tester.getRect(find.text('សម្អាត'));
    print('ClearBtn Rect: $clearBtn');

    final saveBtn =
        tester.getRect(find.textContaining('រក្សាទុកប្រតិបត្តិការ'));
    print('SaveBtn Rect: $saveBtn');
  });
}

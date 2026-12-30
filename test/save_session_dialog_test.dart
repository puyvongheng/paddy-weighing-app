import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rice_weight_manager/features/customers/domain/customer_model.dart';
import 'package:rice_weight_manager/features/customers/domain/customer_providers.dart';
import 'package:rice_weight_manager/features/rice_types/domain/rice_type_model.dart';
import 'package:rice_weight_manager/features/rice_types/domain/rice_type_providers.dart';
import 'package:rice_weight_manager/features/weighing/domain/weighing_controller.dart';
import 'package:rice_weight_manager/features/weighing/domain/weighing_providers.dart';
import 'package:rice_weight_manager/features/weighing/presentation/screens/save_session_dialog.dart';

void main() {
  Widget buildTestApp(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () => SaveSessionDialog.show(context: context, ref: ref),
              child: const Text('Open Save'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('SaveSessionDialog shows continue weighing option for new session', (tester) async {
    final container = ProviderContainer(
      overrides: [
        customersStreamProvider.overrideWith((ref) => Stream.value(<CustomerModel>[])),
        activeRiceTypesStreamProvider.overrideWith((ref) => Stream.value(<RiceTypeModel>[])),
      ],
    );
    addTearDown(container.dispose);

    container.read(weighingControllerProvider.notifier).addBagWeight(50.0);

    await tester.pumpWidget(buildTestApp(container));
    await tester.tap(find.text('Open Save'));
    await tester.pumpAndSettle();

    expect(find.text('បន្តថ្លឹងទៀត (មិនសម្អាតតារាង)'), findsOneWidget);
    expect(find.text('Save ធម្មតា (កែប្រែចាស់)'), findsNothing);
    expect(find.text('Save Copy (ចម្លងថ្មី)'), findsNothing);
  });

  testWidgets('SaveSessionDialog shows Save Normal vs Save Copy when continuing session', (tester) async {
    final container = ProviderContainer(
      overrides: [
        customersStreamProvider.overrideWith((ref) => Stream.value(<CustomerModel>[])),
        activeRiceTypesStreamProvider.overrideWith((ref) => Stream.value(<RiceTypeModel>[])),
      ],
    );
    addTearDown(container.dispose);

    container.read(weighingControllerProvider.notifier).loadSession(
      sessionId: 42,
      uuid: 'test-uuid',
      pricePerKg: 1200,
      date: DateTime(2026, 11, 27),
      bags: [
        BagWeightEntry(bagNumber: 1, weightKg: 55.0, createdAt: DateTime(2026, 11, 27)),
      ],
      status: SessionStatus.draft,
    );

    await tester.pumpWidget(buildTestApp(container));
    await tester.tap(find.text('Open Save'));
    await tester.pumpAndSettle();

    expect(find.text('ជម្រើសរក្សាទុក (ប្រតិបត្តិការ #42):'), findsOneWidget);
    expect(find.text('Save ធម្មតា (កែប្រែចាស់)'), findsOneWidget);
    expect(find.text('Save Copy (ចម្លងថ្មី)'), findsOneWidget);
    expect(find.text('បន្តថ្លឹងទៀត (មិនសម្អាតតារាង)'), findsOneWidget);

    final copyFinder = find.text('Save Copy (ចម្លងថ្មី)');
    await tester.ensureVisible(copyFinder);
    await tester.tap(copyFinder);
    await tester.pumpAndSettle();
    expect(find.text('Save Copy ផ្លូវការ'), findsOneWidget);
  });
}

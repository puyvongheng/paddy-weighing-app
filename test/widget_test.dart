import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rice_weight_manager/app/app.dart';

void main() {
  testWidgets('App smoke test: launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RiceWeightApp(),
      ),
    );

    // Initial pump and settle
    await tester.pump();
    expect(find.byType(RiceWeightApp), findsOneWidget);
  });
}

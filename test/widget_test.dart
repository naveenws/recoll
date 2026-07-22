import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recall_space/main.dart';

void main() {
  testWidgets('RecallSpaceApp builds successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RecallSpaceApp(),
      ),
    );
    expect(find.byType(RecallSpaceApp), findsOneWidget);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:topperhubv1/app/app.dart';

void main() {
  testWidgets('TopperHubApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: TopperHubApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Student OS'), findsOneWidget);
  });
}
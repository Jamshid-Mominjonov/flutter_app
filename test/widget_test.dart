import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('Projects list opens Shoes shop', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Shoes shop user flow'), findsOneWidget);
    expect(find.text('Drawer'), findsOneWidget);

    await tester.tap(find.text('Shoes shop user flow'));
    await tester.pumpAndSettle();

    expect(find.text('Air Max 90'), findsOneWidget);
  });
}

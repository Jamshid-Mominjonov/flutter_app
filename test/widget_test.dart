import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('Shoes list is shown', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Shoes'), findsOneWidget);
    expect(find.text('Air Max 90'), findsOneWidget);
  });
}

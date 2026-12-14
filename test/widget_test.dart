import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('Projects list shows ball and heart animations', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('1. Koptok: built-in implicit'), findsOneWidget);
    expect(find.text('5. Yurak: built-in implicit'), findsOneWidget);
  });
}

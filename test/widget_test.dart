import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('Projects list opens CustomPaint lines', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('CustomPaint 1: chiziq, plus, X'));
    await tester.pumpAndSettle();

    expect(find.text('Line'), findsOneWidget);
  });
}

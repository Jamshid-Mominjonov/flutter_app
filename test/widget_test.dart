import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('My first app shows Flutter info', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('My first app'), findsOneWidget);
    expect(find.text('Flutter nima?'), findsOneWidget);
  });
}

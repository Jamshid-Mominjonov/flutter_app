import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task/app.dart';

void main() {
  testWidgets('Login page: CANCEL clears fields, NEXT opens home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShrineApp());

    expect(find.text('SHRINE'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'jamshid');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.text('CANCEL'));
    await tester.pump();
    expect(find.text('jamshid'), findsNothing);

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('You did it!'), findsOneWidget);
  });
}

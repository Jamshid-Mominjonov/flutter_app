import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('Drawer opens with menu items', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('My main account'), findsOneWidget);
    expect(find.text('Wallets (2)'), findsOneWidget);
    expect(find.byType(Drawer), findsOneWidget);
  });
}

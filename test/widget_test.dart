import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('Splash opens onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Enjoy a seamless\nexperience.'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}

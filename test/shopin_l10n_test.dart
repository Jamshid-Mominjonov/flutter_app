import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task/l10n/app_localizations.dart';
import 'package:task/shopin/app.dart';
import 'package:task/shopin/state.dart';

void main() {
  group('Shopin localization', () {
    testWidgets('Welcome screen follows the selected language', (tester) async {
      localeController.use(const Locale('uz'));
      await tester.pumpWidget(const ShopinApp());
      await tester.pumpAndSettle();
      expect(find.text('Boshlash'), findsOneWidget);

      localeController.use(const Locale('ru'));
      await tester.pumpAndSettle();
      expect(find.text('Начать'), findsOneWidget);

      localeController.use(const Locale('en'));
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    test('Plural forms are correct for every language', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final uz = lookupAppLocalizations(const Locale('uz'));
      final ru = lookupAppLocalizations(const Locale('ru'));

      expect(en.itemsCount(1), '1 item');
      expect(en.itemsCount(3), '3 items');
      expect(uz.itemsCount(3), '3 ta mahsulot');
      expect(ru.itemsCount(1), '1 товар');
      expect(ru.itemsCount(3), '3 товара');
      expect(ru.itemsCount(5), '5 товаров');
      expect(ru.reviewsCount(21), '21 отзыв');
    });
  });
}

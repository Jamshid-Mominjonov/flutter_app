import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task/contact_book/contact.dart';
import 'package:task/contact_book/contact_book_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Search by name, phone and email', () async {
    final store = ContactStore();
    await store.load();

    store.search('akbar');
    expect(store.visible.map((c) => c.name), ['Akbar Karimov']);

    store.search('93 345');
    expect(store.visible.map((c) => c.name), ['Dilnoza Rahimova']);

    store.search('company.uz');
    expect(store.visible.length, 2);
  });

  test('Categories and important contacts', () async {
    final store = ContactStore();
    await store.load();

    store.showCategory(ContactCategory.family);
    expect(store.visible.length, 2);
    expect(
      store.visible.every((c) => c.category == ContactCategory.family),
      isTrue,
    );

    store.showFavorites();
    expect(store.visible.length, 2);

    store.showAll();
    final target = store.visible.firstWhere((c) => c.name == 'Bobur Aliyev');
    store.toggleFavorite(target);
    expect(store.favoriteCount, 3);
  });

  testWidgets('Quick search filters the list', (tester) async {
    await tester.pumpWidget(const ContactBookApp());
    await tester.pumpAndSettle();
    expect(find.text('Sardor Toshmatov'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'dil');
    await tester.pumpAndSettle();
    expect(find.text('Sardor Toshmatov'), findsNothing);
    expect(find.textContaining('Rahimova', findRichText: true), findsOneWidget);
  });
}

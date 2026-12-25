import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:task/products/product.dart';
import 'package:task/products/products_api.dart';
import 'package:task/products/products_store.dart';

http.Response reply(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Map<String, Object?> productJson(int id, [String title = 'Phone']) => {
  'id': id,
  'title': '$title $id',
  'description': 'desc',
  'category': 'smartphones',
  'price': 9.99,
  'rating': 4.5,
  'stock': 3,
  'brand': 'Apple',
  'thumbnail': '',
  'images': <String>[],
};

void main() {
  group('DummyJSON Products', () {
    late List<http.Request> requests;
    late ProductsApi api;

    setUp(() {
      requests = [];
      api = ProductsApi(
        client: MockClient((request) async {
          requests.add(request);
          final path = request.url.path;
          if (request.method == 'GET' && path == '/products') {
            final skip = int.parse(request.url.queryParameters['skip']!);
            return reply({
              'products': [productJson(skip + 1), productJson(skip + 2)],
              'total': 4,
              'skip': skip,
              'limit': 2,
            });
          }
          if (request.method == 'GET' && path == '/products/search') {
            return reply({
              'products': [productJson(7, 'iPhone')],
              'total': 1,
              'skip': 0,
              'limit': 20,
            });
          }
          if (request.method == 'POST') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            return reply({'id': 1, ...body}, 201);
          }
          if (request.method == 'PUT') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            return reply({...productJson(1), ...body});
          }
          if (request.method == 'DELETE') {
            return reply({...productJson(1), 'isDeleted': true});
          }
          return reply({'message': 'Not found'}, 404);
        }),
      );
    });

    const input = ProductInput(
      title: 'New',
      description: 'd',
      category: 'beauty',
      price: 5,
      stock: 2,
      brand: 'B',
    );

    test('GET, POST, PUT and DELETE requests', () async {
      final page = await api.getProducts(limit: 2);
      expect(page.products.length, 2);
      expect(requests.last.url.queryParameters, {'limit': '2', 'skip': '0'});

      final search = await api.getProducts(query: 'phone');
      expect(search.products.single.title, 'iPhone 7');
      expect(requests.last.url.queryParameters['q'], 'phone');

      final created = await api.addProduct(input);
      expect(requests.last.url.path, '/products/add');
      expect(requests.last.headers['Content-Type'], contains('json'));
      expect(created.title, 'New');

      final updated = await api.updateProduct(1, input);
      expect(requests.last.method, 'PUT');
      expect(updated.price, 5);

      expect(await api.deleteProduct(1), isTrue);
      expect(requests.last.url.path, '/products/1');

      await expectLater(
        api.getProduct(999),
        throwsA(
          isA<ProductsApiException>().having((e) => e.isNotFound, '404', true),
        ),
      );
    });

    test('Store keeps the list in sync with responses', () async {
      final store = ProductsStore(api);
      await store.refresh();
      expect(store.products.length, 2);
      await store.loadMore();
      expect(store.products.map((p) => p.id), [1, 2, 3, 4]);
      expect(store.hasMore, isFalse);

      final created = await store.add(input);
      expect(created.id, 5);
      expect(store.isLocal(created), isTrue);
      expect(store.products.first.title, 'New');

      await store.update(store.products[1], input.copy(title: 'Edited'));
      expect(store.products[1].title, 'Edited');

      await store.delete(created);
      await store.delete(store.products.first);
      expect(store.products.map((p) => p.id), [2, 3, 4]);
    });
  });
}

extension on ProductInput {
  ProductInput copy({String? title}) => ProductInput(
    title: title ?? this.title,
    description: description,
    category: category,
    price: price,
    stock: stock,
    brand: brand,
  );
}

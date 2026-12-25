import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task/jsonplaceholder/models/models.dart';
import 'package:task/jsonplaceholder/network/api_exception.dart';
import 'package:task/jsonplaceholder/network/api_service.dart';

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final (int, Object) Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const userJson = {
  'id': 1,
  'name': 'Leanne Graham',
  'username': 'Bret',
  'email': 'Sincere@april.biz',
  'address': {
    'street': 'Kulas Light',
    'suite': 'Apt. 556',
    'city': 'Gwenborough',
    'zipcode': '92998-3874',
    'geo': {'lat': '-37.3159', 'lng': '81.1496'},
  },
  'phone': '1-770-736-8031 x56442',
  'website': 'hildegard.org',
  'company': {
    'name': 'Romaguera-Crona',
    'catchPhrase': 'Multi-layered client-server neural-net',
    'bs': 'harness real-time e-markets',
  },
};

void main() {
  group('Freezed models', () {
    test('User with nested objects: fromJson, toJson, ==, copyWith', () {
      final user = User.fromJson(userJson);
      expect(user.initials, 'LG');
      expect(user.address?.geo?.lat, '-37.3159');
      expect(user.company?.name, 'Romaguera-Crona');
      expect(user.toJson(), userJson);
      expect(User.fromJson(userJson), user);
      expect(user.copyWith(name: 'Ervin Howell').initials, 'EH');
    });

    test('Defaults and getters', () {
      final todo = Todo.fromJson({'id': 1, 'userId': 1, 'title': 't'});
      expect(todo.completed, isFalse);
      expect(todo.copyWith(completed: true).completed, isTrue);
      final photo = Photo.fromJson({
        'id': 1,
        'albumId': 1,
        'title': 'p',
        'url': 'https://via.placeholder.com/600/92c952',
        'thumbnailUrl': 'https://via.placeholder.com/150/92c952',
      });
      expect(photo.colorValue, 0xFF92C952);
    });
  });

  group('Dio API', () {
    late FakeAdapter adapter;
    late JsonPlaceholderApi api;

    setUp(() {
      adapter = FakeAdapter(
        (options) => switch (options.path) {
          '/users' => (200, [userJson]),
          '/albums' => (
            200,
            [
              {'id': 1, 'userId': 1, 'title': 'a'},
              {'id': 2, 'userId': 1, 'title': 'b'},
            ],
          ),
          '/posts' => (
            200,
            [
              {'id': 1, 'userId': 1, 'title': 't', 'body': 'b'},
            ],
          ),
          _ => (404, <String, Object>{}),
        },
      );
      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://jsonplaceholder.typicode.com',
          listFormat: ListFormat.multi,
        ),
      )..httpClientAdapter = adapter;
      api = JsonPlaceholderApi(dio: dio);
    });

    test('Paths and query parameters', () async {
      expect((await api.getUsers()).single.name, 'Leanne Graham');
      expect((await api.getPosts(1)).single.title, 't');
      expect(adapter.requests.last.queryParameters, {'userId': 1});
      await expectLater(api.getUserPhotos(1), throwsA(isA<ApiException>()));
      expect(adapter.requests.last.uri.query, 'albumId=1&albumId=2');
    });

    test('404 becomes ApiException with status code', () async {
      await expectLater(
        api.getTodos(1),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });
  });
}

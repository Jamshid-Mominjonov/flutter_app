import 'dart:convert';

import 'package:http/http.dart' as http;

import 'product.dart';

class ProductsApiException implements Exception {
  const ProductsApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

class ProductsApi {
  ProductsApi({http.Client? client}) : _client = client ?? http.Client();

  static const baseUrl = 'https://dummyjson.com/products';
  static const _headers = {'Content-Type': 'application/json'};

  final http.Client _client;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request();
    } catch (_) {
      throw const ProductsApiException("Internetga ulanib bo'lmadi");
    }
    final body = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductsApiException(
        body['message'] as String? ?? 'Server xatosi: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  Future<ProductPage> getProducts({
    int limit = 20,
    int skip = 0,
    String query = '',
  }) async {
    final params = {'limit': '$limit', 'skip': '$skip'};
    final text = query.trim();
    final uri = text.isEmpty
        ? _uri('', params)
        : _uri('/search', {...params, 'q': text});
    return ProductPage.fromJson(await _send(() => _client.get(uri)));
  }

  Future<Product> getProduct(int id) async {
    return Product.fromJson(await _send(() => _client.get(_uri('/$id'))));
  }

  Future<Product> addProduct(ProductInput input) async {
    final json = await _send(
      () => _client.post(
        _uri('/add'),
        headers: _headers,
        body: jsonEncode(input.toJson()),
      ),
    );
    return Product.fromJson(json);
  }

  Future<Product> updateProduct(int id, ProductInput input) async {
    final json = await _send(
      () => _client.put(
        _uri('/$id'),
        headers: _headers,
        body: jsonEncode(input.toJson()),
      ),
    );
    return Product.fromJson(json);
  }

  Future<bool> deleteProduct(int id) async {
    final json = await _send(() => _client.delete(_uri('/$id')));
    return json['isDeleted'] == true;
  }

  void close() => _client.close();
}

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

Dio createDio({String baseUrl = 'https://jsonplaceholder.typicode.com'}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
      listFormat: ListFormat.multi,
      headers: {'Accept': 'application/json'},
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(requestHeader: false, responseHeader: false),
    );
  }
  return dio;
}

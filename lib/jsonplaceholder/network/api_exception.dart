import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final message = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'Server javob bermadi (timeout)',
      DioExceptionType.connectionError => "Internetga ulanib bo'lmadi",
      DioExceptionType.badResponse => 'Server xatosi: $status',
      DioExceptionType.cancel => "So'rov bekor qilindi",
      _ => "Noma'lum xatolik: ${error.message}",
    };
    return ApiException(message, statusCode: status);
  }

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  factory ApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    String message = error.message ?? 'Unexpected network error';
    String? code;

    if (data is Map) {
      final rawCode = data['messageCode'] ?? data['message_code'] ?? data['code'];
      if (rawCode != null) code = rawCode.toString();

      final rawMessage = data['message'] ?? data['error'] ?? data['detail'];
      if (rawMessage != null) {
        message = rawMessage.toString();
      } else if (code != null && code.isNotEmpty) {
        message = code;
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Connection timed out. Please try again.';
      case DioExceptionType.connectionError:
        message = 'Unable to reach the server.';
      case DioExceptionType.cancel:
        message = 'Request was cancelled.';
      case DioExceptionType.badResponse:
        message = message;
      default:
        break;
    }

    return ApiException(message: message, statusCode: status, code: code);
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

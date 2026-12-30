import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';

/// Common backend envelope:
/// ```json
/// { "messageCode": "data.success", "data": { ... } | [ ... ] | null }
/// ```
class ApiResponse<T> {
  const ApiResponse({
    required this.messageCode,
    this.data,
  });

  final String messageCode;
  final T? data;

  bool get isSuccess => messageCode.startsWith('data.');

  bool get isError => messageCode.startsWith('error.');

  /// Parse object payload: `data: { ... }`.
  static ApiResponse<T> parseObject<T>(
    Object? body, {
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    final map = _requireMap(body);
    final messageCode = _readMessageCode(map);
    _throwIfError(messageCode, map);

    final raw = map['data'];
    if (raw == null) {
      throw ApiException(
        message: messageCode.isEmpty ? 'Empty response data' : messageCode,
        code: messageCode.isEmpty ? 'empty_data' : messageCode,
      );
    }
    if (raw is! Map) {
      throw ApiException(
        message: 'Expected object data, got ${raw.runtimeType}',
        code: messageCode,
      );
    }

    return ApiResponse<T>(
      messageCode: messageCode,
      data: fromJson(Map<String, dynamic>.from(raw)),
    );
  }

  /// Parse list payload: `data: [ {...}, {...} ]`.
  static ApiResponse<List<T>> parseList<T>(
    Object? body, {
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    final map = _requireMap(body);
    final messageCode = _readMessageCode(map);
    _throwIfError(messageCode, map);

    final raw = map['data'];
    if (raw == null) {
      throw ApiException(
        message: messageCode.isEmpty ? 'Empty response data' : messageCode,
        code: messageCode.isEmpty ? 'empty_data' : messageCode,
      );
    }
    if (raw is! List) {
      throw ApiException(
        message: 'Expected list data, got ${raw.runtimeType}',
        code: messageCode,
      );
    }

    final items = <T>[];
    for (final item in raw) {
      if (item is! Map) {
        throw ApiException(
          message: 'Expected list of objects',
          code: messageCode,
        );
      }
      items.add(fromJson(Map<String, dynamic>.from(item)));
    }

    return ApiResponse<List<T>>(
      messageCode: messageCode,
      data: items,
    );
  }

  /// Success without meaningful data (`data: null` but `messageCode` is success).
  static ApiResponse<void> parseEmpty(Object? body) {
    final map = _requireMap(body);
    final messageCode = _readMessageCode(map);
    _throwIfError(messageCode, map);
    return ApiResponse<void>(messageCode: messageCode);
  }

  /// Require non-null [data] after parse.
  T requireData() {
    final value = data;
    if (value == null) {
      throw ApiException(
        message: messageCode.isEmpty ? 'Missing response data' : messageCode,
        code: messageCode.isEmpty ? 'empty_data' : messageCode,
      );
    }
    return value;
  }

  static Map<String, dynamic> _requireMap(Object? body) {
    if (body is Map<String, dynamic>) return body;
    if (body is Map) return Map<String, dynamic>.from(body);
    throw const ApiException(
      message: 'Invalid response body',
      code: 'invalid_body',
    );
  }

  static String _readMessageCode(Map<String, dynamic> map) {
    final raw = map['messageCode'] ?? map['message_code'];
    return raw?.toString() ?? '';
  }

  static void _throwIfError(String messageCode, Map<String, dynamic> map) {
    if (!messageCode.startsWith('error.')) return;

    final detail = map['message'] ?? map['error'] ?? map['detail'];
    throw ApiException(
      message: detail?.toString() ?? messageCode,
      code: messageCode,
    );
  }
}

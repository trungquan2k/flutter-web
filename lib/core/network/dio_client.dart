import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/auth/session_cookie_service.dart';
import 'package:personal_ideal_web/core/config/app_config.dart';
import 'package:personal_ideal_web/core/network/interceptors/auth_interceptor.dart';
import 'package:personal_ideal_web/core/network/interceptors/error_interceptor.dart';
import 'package:personal_ideal_web/core/network/interceptors/logging_interceptor.dart';
import 'package:personal_ideal_web/core/network/interceptors/response_status_interceptor.dart';

class DioClient {
  DioClient({
    required SessionCookieService cookies,
    required ForceLogoutCallback onForceLogout,
    required VoidCallbackAsync onForbidden,
    required VoidCallbackAsync onNotFound,
    Dio? dio,
  }) : _dio = dio ?? Dio() {
    _dio
      ..options = BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        sendTimeout: const Duration(seconds: 8),
        headers: const {
          Headers.acceptHeader: Headers.jsonContentType,
          Headers.contentTypeHeader: Headers.jsonContentType,
        },
        responseType: ResponseType.json,
      )
      ..interceptors.addAll([
        AuthInterceptor(cookies),
        LoggingInterceptor(),
        ResponseStatusInterceptor(
          onForceLogout: onForceLogout,
          onForbidden: onForbidden,
          onNotFound: onNotFound,
        ),
        ErrorInterceptor(),
      ]);
  }

  final Dio _dio;

  Dio get dio => _dio;

  /// Rebuild base URL after flavor switch (usually set once at bootstrap).
  void applyBaseUrl([String? baseUrl]) {
    _dio.options.baseUrl = baseUrl ?? AppConfig.apiBaseUrl;
  }
}

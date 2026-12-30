import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/auth/session_cookie_service.dart';
import 'package:personal_ideal_web/core/config/app_config.dart';

/// Attaches session token to every request (Authorization + cookie header).
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._cookies);

  final SessionCookieService _cookies;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _cookies.readSessionToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      options.headers['Cookie'] = '${AppConfig.sessionCookieName}=$token';
    }
    handler.next(options);
  }
}

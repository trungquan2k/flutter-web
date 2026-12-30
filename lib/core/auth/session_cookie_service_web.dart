import 'package:personal_ideal_web/core/auth/session_cookie_service.dart';
import 'package:personal_ideal_web/core/config/app_config.dart';
import 'package:web/web.dart' as web;

SessionCookieService createSessionCookieService() =>
    WebSessionCookieService();

class WebSessionCookieService
    with SessionCookieHelpers
    implements SessionCookieService {
  @override
  String? readSessionToken() {
    return parseCookieValue(
      web.document.cookie,
      AppConfig.sessionCookieName,
    );
  }

  @override
  void writeSessionToken(String token, {int? maxAgeSeconds}) {
    web.document.cookie = buildSetCookieValue(
      Uri.encodeComponent(token),
      maxAgeSeconds: maxAgeSeconds ?? AppConfig.sessionMaxAgeSeconds,
    );
  }

  @override
  void clearSessionToken() {
    web.document.cookie = buildClearCookieValue();
  }

  @override
  bool get hasSession {
    final token = readSessionToken();
    return token != null && token.isNotEmpty;
  }
}

import 'package:personal_ideal_web/core/auth/session_cookie_service_stub.dart'
    if (dart.library.js_interop) 'package:personal_ideal_web/core/auth/session_cookie_service_web.dart';
import 'package:personal_ideal_web/core/config/app_config.dart';

/// Reads/writes a fake browser session cookie for web auth.
abstract class SessionCookieService {
  factory SessionCookieService() => createSessionCookieService();

  String? readSessionToken();

  void writeSessionToken(String token, {int? maxAgeSeconds});

  void clearSessionToken();

  bool get hasSession {
    final token = readSessionToken();
    return token != null && token.isNotEmpty;
  }
}

mixin SessionCookieHelpers {
  String buildSetCookieValue(
    String token, {
    int maxAgeSeconds = AppConfig.sessionMaxAgeSeconds,
  }) {
    return '${AppConfig.sessionCookieName}=$token; '
        'path=/; max-age=$maxAgeSeconds; SameSite=Lax';
  }

  String buildClearCookieValue() {
    return '${AppConfig.sessionCookieName}=; path=/; max-age=0; SameSite=Lax';
  }

  String? parseCookieValue(String cookieHeader, String name) {
    if (cookieHeader.isEmpty) return null;
    for (final part in cookieHeader.split(';')) {
      final pair = part.trim();
      final eq = pair.indexOf('=');
      if (eq <= 0) continue;
      final key = pair.substring(0, eq).trim();
      if (key != name) continue;
      final value = pair.substring(eq + 1).trim();
      return value.isEmpty ? null : Uri.decodeComponent(value);
    }
    return null;
  }
}

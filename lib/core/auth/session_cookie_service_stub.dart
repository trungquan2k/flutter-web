import 'package:personal_ideal_web/core/auth/session_cookie_service.dart';

SessionCookieService createSessionCookieService() =>
    _InMemorySessionCookieService();

/// Non-web fallback (unit tests / analyzer) — keeps token in memory only.
class _InMemorySessionCookieService
    with SessionCookieHelpers
    implements SessionCookieService {
  String? _token;

  @override
  String? readSessionToken() => _token;

  @override
  void writeSessionToken(String token, {int? maxAgeSeconds}) {
    _token = token;
  }

  @override
  void clearSessionToken() {
    _token = null;
  }

  @override
  bool get hasSession {
    final token = readSessionToken();
    return token != null && token.isNotEmpty;
  }
}

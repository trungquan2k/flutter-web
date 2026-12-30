/// Central API path constants + helpers for interceptor auth rules.
abstract final class ApiPaths {
  static const login = '/auth/login';
  static const signup = '/auth/signup';
  static const register = '/auth/register';
  static const forgotPassword = '/auth/forgot-password';
  static const forgot = '/auth/forgot';
  static const resetPassword = '/auth/reset-password';
  static const me = '/auth/me';
  static const logout = '/auth/logout';
  static const chat = '/chat';

  /// 401 on these endpoints = credential/validation failure — do NOT force logout.
  static const Set<String> publicAuth = {
    login,
    signup,
    register,
    forgotPassword,
    forgot,
    resetPassword,
  };

  static String normalize(String path) {
    final withoutQuery = path.split('?').first.trim();
    if (withoutQuery.isEmpty) return '/';
    return withoutQuery.startsWith('/') ? withoutQuery : '/$withoutQuery';
  }

  static bool isPublicAuth(String path) {
    final normalized = normalize(path);
    return publicAuth.any(
      (endpoint) =>
          normalized == endpoint || normalized.endsWith(endpoint),
    );
  }
}

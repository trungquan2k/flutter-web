import 'package:personal_ideal_web/core/network/api_paths.dart';

enum HttpStatusAction {
  none,
  forceLogout,
  goForbidden,
  goNotFound,
}

/// Pure decision helper — unit-testable without Dio/Flutter.
abstract final class HttpStatusActionResolver {
  static HttpStatusAction resolve({
    required int? statusCode,
    required String path,
    bool skipGlobalHandling = false,
  }) {
    if (skipGlobalHandling || statusCode == null) {
      return HttpStatusAction.none;
    }

    return switch (statusCode) {
      401 => ApiPaths.isPublicAuth(path)
          ? HttpStatusAction.none
          : HttpStatusAction.forceLogout,
      403 => HttpStatusAction.goForbidden,
      404 => HttpStatusAction.goNotFound,
      _ => HttpStatusAction.none,
    };
  }
}

/// Request option keys for Dio [RequestOptions.extra].
abstract final class DioExtraKeys {
  /// Set `true` to skip global 401/403/404 side-effects for one request.
  static const skipGlobalErrorHandling = 'skipGlobalErrorHandling';
}

import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/network/http_status_action.dart';
import 'package:personal_ideal_web/core/utils/app_logger.dart';

typedef ForceLogoutCallback = Future<void> Function();
typedef VoidCallbackAsync = void Function();

/// Handles global HTTP side-effects:
/// - 401 on protected APIs → force logout
/// - 401 on login/forgot/signup → no logout (credential failure)
/// - 403 → forbidden page
/// - 404 → not-found page
class ResponseStatusInterceptor extends Interceptor {
  ResponseStatusInterceptor({
    required ForceLogoutCallback onForceLogout,
    required VoidCallbackAsync onForbidden,
    required VoidCallbackAsync onNotFound,
  })  : _onForceLogout = onForceLogout,
        _onForbidden = onForbidden,
        _onNotFound = onNotFound;

  final ForceLogoutCallback _onForceLogout;
  final VoidCallbackAsync _onForbidden;
  final VoidCallbackAsync _onNotFound;

  bool _handlingLogout = false;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final skip = err.requestOptions.extra[DioExtraKeys.skipGlobalErrorHandling] ==
        true;
    final action = HttpStatusActionResolver.resolve(
      statusCode: err.response?.statusCode,
      path: err.requestOptions.path,
      skipGlobalHandling: skip,
    );

    switch (action) {
      case HttpStatusAction.forceLogout:
        _scheduleForceLogout();
      case HttpStatusAction.goForbidden:
        Future.microtask(_onForbidden);
      case HttpStatusAction.goNotFound:
        Future.microtask(_onNotFound);
      case HttpStatusAction.none:
        break;
    }

    handler.next(err);
  }

  void _scheduleForceLogout() {
    if (_handlingLogout) return;
    _handlingLogout = true;
    Future.microtask(() async {
      try {
        AppLogger.w('[HTTP] 401 on protected API — forcing logout');
        await _onForceLogout();
      } finally {
        _handlingLogout = false;
      }
    });
  }
}

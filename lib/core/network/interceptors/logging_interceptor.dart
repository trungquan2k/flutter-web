import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';
import 'package:personal_ideal_web/core/utils/app_logger.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_enabled) {
      AppLogger.d(
        '[HTTP →] ${options.method} ${options.uri}\n'
        'headers=${options.headers}\n'
        'data=${options.data}',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (_enabled) {
      AppLogger.d(
        '[HTTP ←] ${response.statusCode} ${response.requestOptions.uri}\n'
        'data=${response.data}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_enabled) {
      AppLogger.e(
        '[HTTP ✕] ${err.response?.statusCode} ${err.requestOptions.uri}',
        err,
        err.stackTrace,
      );
    }
    handler.next(err);
  }

  bool get _enabled => FlavorConfig.instance.flavor != AppFlavor.prod;
}

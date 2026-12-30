import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';

/// Maps [DioException] → [ApiException] for callers.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ApiException.fromDio(err),
        stackTrace: err.stackTrace,
        message: err.message,
      ),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/auth/default_permissions.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';
import 'package:personal_ideal_web/core/network/api_paths.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/core/network/models/api_response.dart';
import 'package:personal_ideal_web/core/utils/app_logger.dart';
import 'package:personal_ideal_web/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:personal_ideal_web/features/auth/data/models/login_request_dto.dart';
import 'package:personal_ideal_web/features/auth/data/models/login_response_dto.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  static const fakeEmail = 'admin@personalideal.dev';
  static const fakePassword = 'password';

  @override
  Future<LoginResponseDto> login(LoginRequestDto request) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.login,
        data: request.toJson(),
        options: Options(
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );
      return ApiResponse.parseObject(
        response.data,
        fromJson: LoginResponseDto.fromJson,
      ).requireData();
    } on DioException catch (error) {
      // Backend chưa sẵn — fake session trên non-prod để UI chạy được.
      if (_canUseFakeFallback(error)) {
        AppLogger.w(
          '[AuthApi] Backend unreachable — using fake login fallback',
        );
        return _fakeLogin(request);
      }
      final apiError = error.error;
      if (apiError is ApiException) throw apiError;
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<UserDto> me() async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.me);
      return ApiResponse.parseObject(
        response.data,
        fromJson: UserDto.fromJson,
      ).requireData();
    } on DioException catch (error) {
      final apiError = error.error;
      if (apiError is ApiException) throw apiError;
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<void> logout() async {
    try {
      final response = await _dio.post<dynamic>(ApiPaths.logout);
      if (response.data != null) {
        ApiResponse.parseEmpty(response.data);
      }
    } on DioException catch (error) {
      // Logout local vẫn OK nếu server offline.
      AppLogger.w('[AuthApi] logout remote failed: ${error.message}');
    }
  }

  bool _canUseFakeFallback(DioException error) {
    if (FlavorConfig.instance.flavor == AppFlavor.prod) return false;
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.unknown ||
        error.response == null;
  }

  LoginResponseDto _fakeLogin(LoginRequestDto request) {
    final email = request.email.trim().toLowerCase();
    if (email != fakeEmail || request.password != fakePassword) {
      throw const ApiException(
        message:
            'Invalid credentials. Use $fakeEmail / $fakePassword',
        statusCode: 401,
        code: 'invalid_credentials',
      );
    }

    final token =
        'fake.$email.${DateTime.now().millisecondsSinceEpoch}';
    return LoginResponseDto(
      token: token,
      user: UserDto(
        id: email,
        email: email,
        displayName: email.split('@').first,
        permissions: DefaultPermissions.demoUser,
      ),
    );
  }
}

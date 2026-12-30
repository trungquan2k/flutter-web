import 'package:personal_ideal_web/features/auth/data/models/login_request_dto.dart';
import 'package:personal_ideal_web/features/auth/data/models/login_response_dto.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseDto> login(LoginRequestDto request);

  Future<UserDto> me();

  Future<void> logout();
}

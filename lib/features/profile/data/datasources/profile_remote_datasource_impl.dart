import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/network/models/api_response.dart';
import 'package:personal_ideal_web/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:personal_ideal_web/features/profile/data/models/profile_dto.dart';

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  // TODO: move to ApiPaths when endpoint is final
  static const _basePath = '/profile';

  @override
  Future<ProfileDto> fetchProfile(String id) async {
    final response = await _dio.get<dynamic>('$_basePath/$id');
    return ApiResponse.parseObject(
      response.data,
      fromJson: ProfileDto.fromJson,
    ).requireData();
  }

  @override
  Future<List<ProfileDto>> fetchProfileList() async {
    final response = await _dio.get<dynamic>(_basePath);
    return ApiResponse.parseList(
      response.data,
      fromJson: ProfileDto.fromJson,
    ).requireData();
  }
}

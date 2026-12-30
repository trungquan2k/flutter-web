import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/network/models/api_response.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_remote_datasource.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/data/models/{{name.snakeCase()}}_dto.dart';

class {{name.pascalCase()}}RemoteDataSourceImpl
    implements {{name.pascalCase()}}RemoteDataSource {
  {{name.pascalCase()}}RemoteDataSourceImpl(this._dio);

  final Dio _dio;

  // TODO: move to ApiPaths when endpoint is final
  static const _basePath = '/{{name.snakeCase()}}';

  @override
  Future<{{name.pascalCase()}}Dto> fetch{{name.pascalCase()}}(String id) async {
    final response = await _dio.get<dynamic>('$_basePath/$id');
    return ApiResponse.parseObject(
      response.data,
      fromJson: {{name.pascalCase()}}Dto.fromJson,
    ).requireData();
  }

  @override
  Future<List<{{name.pascalCase()}}Dto>> fetch{{name.pascalCase()}}List() async {
    final response = await _dio.get<dynamic>(_basePath);
    return ApiResponse.parseList(
      response.data,
      fromJson: {{name.pascalCase()}}Dto.fromJson,
    ).requireData();
  }
}

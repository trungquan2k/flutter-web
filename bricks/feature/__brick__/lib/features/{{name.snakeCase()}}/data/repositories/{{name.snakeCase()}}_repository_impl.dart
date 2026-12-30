import 'package:personal_ideal_web/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_remote_datasource.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}_entity.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/repositories/{{name.snakeCase()}}_repository.dart';

class {{name.pascalCase()}}RepositoryImpl implements {{name.pascalCase()}}Repository {
  {{name.pascalCase()}}RepositoryImpl({
    required {{name.pascalCase()}}RemoteDataSource remote,
  }) : _remote = remote;

  final {{name.pascalCase()}}RemoteDataSource _remote;

  @override
  Future<{{name.pascalCase()}}Entity> get{{name.pascalCase()}}(String id) async {
    final dto = await _remote.fetch{{name.pascalCase()}}(id);
    return dto.toEntity();
  }

  @override
  Future<List<{{name.pascalCase()}}Entity>> get{{name.pascalCase()}}List() async {
    final list = await _remote.fetch{{name.pascalCase()}}List();
    return list.map((e) => e.toEntity()).toList();
  }
}

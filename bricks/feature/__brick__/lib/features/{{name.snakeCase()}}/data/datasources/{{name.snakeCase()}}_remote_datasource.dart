import 'package:personal_ideal_web/features/{{name.snakeCase()}}/data/models/{{name.snakeCase()}}_dto.dart';

abstract class {{name.pascalCase()}}RemoteDataSource {
  Future<{{name.pascalCase()}}Dto> fetch{{name.pascalCase()}}(String id);

  Future<List<{{name.pascalCase()}}Dto>> fetch{{name.pascalCase()}}List();
}

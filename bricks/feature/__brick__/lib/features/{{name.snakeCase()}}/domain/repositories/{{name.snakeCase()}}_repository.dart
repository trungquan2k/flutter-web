import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}_entity.dart';

abstract class {{name.pascalCase()}}Repository {
  Future<{{name.pascalCase()}}Entity> get{{name.pascalCase()}}(String id);

  Future<List<{{name.pascalCase()}}Entity>> get{{name.pascalCase()}}List();
}

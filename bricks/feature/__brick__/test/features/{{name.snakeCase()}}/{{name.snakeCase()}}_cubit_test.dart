import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}_entity.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/repositories/{{name.snakeCase()}}_repository.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/presentation/cubit/{{name.snakeCase()}}_cubit.dart';

class _Fake{{name.pascalCase()}}Repository implements {{name.pascalCase()}}Repository {
  @override
  Future<{{name.pascalCase()}}Entity> get{{name.pascalCase()}}(String id) async {
    return {{name.pascalCase()}}Entity(id: id, title: 'Demo');
  }

  @override
  Future<List<{{name.pascalCase()}}Entity>> get{{name.pascalCase()}}List() async {
    return const [
      {{name.pascalCase()}}Entity(id: '1', title: 'One'),
      {{name.pascalCase()}}Entity(id: '2', title: 'Two'),
    ];
  }
}

void main() {
  test('{{name.pascalCase()}}Cubit loadList success', () async {
    final cubit = {{name.pascalCase()}}Cubit(_Fake{{name.pascalCase()}}Repository());
    await cubit.loadList();
    expect(cubit.state.status, {{name.pascalCase()}}Status.success);
    expect(cubit.state.items.length, 2);
    await cubit.close();
  });
}

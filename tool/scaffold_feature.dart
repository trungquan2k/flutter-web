#!/usr/bin/env dart
// ignore_for_file: avoid_print

import 'dart:io';

/// Scaffold a clean-architecture feature + auto-wire DI / router / permissions.
///
/// Usage:
///   fvm dart run tool/scaffold_feature.dart profile
///   fvm dart run tool/scaffold_feature.dart chat --wire-only
///   make feature name=profile
void main(List<String> args) {
  if (args.isEmpty || args.first.startsWith('-')) {
    stderr.writeln(
      'Usage: dart run tool/scaffold_feature.dart <feature_name> [--wire-only]',
    );
    exit(64);
  }

  final raw = args.first.trim();
  final wireOnly = args.contains('--wire-only');
  final snake = _toSnake(raw);
  final pascal = _toPascal(snake);
  final camel = _toCamel(snake);
  final root = Directory.current;
  final featureDir = Directory('${root.path}/lib/features/$snake');

  if (wireOnly) {
    if (!featureDir.existsSync()) {
      stderr.writeln('Feature not found: lib/features/$snake');
      exit(1);
    }
  } else {
    if (featureDir.existsSync()) {
      stderr.writeln(
        'Feature already exists: lib/features/$snake\n'
        'Use --wire-only to only register DI/routes.',
      );
      exit(1);
    }
    _writeFeatureFiles(root, snake, pascal);
  }

  _wireAll(root, snake, pascal, camel);
  _patchDataSourceToUseApiPaths(root, snake, pascal, camel);

  stdout.writeln('');
  stdout.writeln('Done "$snake".');
  stdout.writeln('  route: /$snake   navigator: AppNavigator.$camel');
  stdout.writeln('  permission: AppPermission.${camel}View');
}

void _writeFeatureFiles(Directory root, String snake, String pascal) {
  final files = <String, String>{
    'lib/features/$snake/domain/entities/${snake}_entity.dart': _entity(pascal),
    'lib/features/$snake/domain/repositories/${snake}_repository.dart':
        _repository(snake, pascal),
    'lib/features/$snake/data/models/${snake}_dto.dart': _dto(snake, pascal),
    'lib/features/$snake/data/datasources/${snake}_remote_datasource.dart':
        _remoteDs(snake, pascal),
    'lib/features/$snake/data/datasources/${snake}_remote_datasource_impl.dart':
        _remoteDsImpl(snake, pascal),
    'lib/features/$snake/data/repositories/${snake}_repository_impl.dart':
        _repositoryImpl(snake, pascal),
    'lib/features/$snake/presentation/cubit/${snake}_cubit.dart':
        _cubit(snake, pascal),
    'lib/features/$snake/presentation/pages/${snake}_page.dart':
        _page(snake, pascal),
    'test/features/$snake/${snake}_cubit_test.dart': _test(snake, pascal),
  };

  for (final entry in files.entries) {
    final file = File('${root.path}/${entry.key}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
    stdout.writeln('  + ${entry.key}');
  }
}

void _wireAll(Directory root, String snake, String pascal, String camel) {
  _wireInjection(root, snake, pascal);
  _wireApiPaths(root, snake, camel);
  _wirePermission(root, camel, snake);
  _wireNavigator(root, snake, camel);
  _wireRoutePermissions(root, camel);
  _wireRouter(root, snake, pascal, camel);
}

void _wireInjection(Directory root, String snake, String pascal) {
  final file = File('${root.path}/lib/core/di/injection.dart');
  var text = file.readAsStringSync();

  final imports = '''
import 'package:personal_ideal_web/features/$snake/data/datasources/${snake}_remote_datasource.dart';
import 'package:personal_ideal_web/features/$snake/data/datasources/${snake}_remote_datasource_impl.dart';
import 'package:personal_ideal_web/features/$snake/data/repositories/${snake}_repository_impl.dart';
import 'package:personal_ideal_web/features/$snake/domain/repositories/${snake}_repository.dart';
import 'package:personal_ideal_web/features/$snake/presentation/cubit/${snake}_cubit.dart';
''';

  if (!text.contains("${snake}_remote_datasource.dart")) {
    // Insert after last personal_ideal_web feature/auth import block, before get_it.
    final marker = "import 'package:get_it/get_it.dart';";
    if (!text.contains(marker)) {
      throw StateError('injection.dart: missing get_it import marker');
    }
    text = text.replaceFirst(marker, '$imports$marker');
    stdout.writeln('  ~ injection.dart (imports)');
  }

  final registration = '''

  // $pascal feature
  sl.registerLazySingleton<${pascal}RemoteDataSource>(
    () => ${pascal}RemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<${pascal}Repository>(
    () => ${pascal}RepositoryImpl(remote: sl<${pascal}RemoteDataSource>()),
  );
  sl.registerFactory<${pascal}Cubit>(
    () => ${pascal}Cubit(sl<${pascal}Repository>()),
  );
''';

  if (!text.contains('${pascal}RemoteDataSource')) {
    final closing = text.lastIndexOf('}');
    if (closing < 0) throw StateError('injection.dart: cannot find closing');
    // Insert before final closing brace of configureDependencies (last `}` of file
    // is class-less — the configureDependencies ends near end).
    // Safer: insert before "// App state" or after Dio registration.
    const anchor = '  // App state';
    if (text.contains(anchor)) {
      text = text.replaceFirst(anchor, '$registration$anchor');
    } else {
      text = '${text.substring(0, closing)}$registration${text.substring(closing)}';
    }
    stdout.writeln('  ~ injection.dart (DI)');
  }

  file.writeAsStringSync(text);
}

void _wireApiPaths(Directory root, String snake, String camel) {
  final file = File('${root.path}/lib/core/network/api_paths.dart');
  var text = file.readAsStringSync();
  if (text.contains('static const $camel =')) {
    return;
  }
  text = text.replaceFirst(
    "static const logout = '/auth/logout';",
    "static const logout = '/auth/logout';\n  static const $camel = '/$snake';",
  );
  file.writeAsStringSync(text);
  stdout.writeln('  ~ api_paths.dart');
}

void _wirePermission(Directory root, String camel, String snake) {
  final file = File('${root.path}/lib/core/auth/app_permission.dart');
  var text = file.readAsStringSync();
  final enumName = '${camel}View';
  if (text.contains('$enumName(')) return;

  // Turn trailing `;` of last enum value into `,` then append new value.
  text = text.replaceFirstMapped(
    RegExp(r"(  [a-zA-Z]+\('[^']+'\));(\n\n  const AppPermission)"),
    (m) => "${m[1]},\n  $enumName('$snake.view');${m[2]}",
  );

  if (!text.contains('$enumName(')) {
    throw StateError('app_permission.dart: failed to insert $enumName');
  }

  file.writeAsStringSync(text);
  stdout.writeln('  ~ app_permission.dart');
}

void _wireNavigator(Directory root, String snake, String camel) {
  final file = File('${root.path}/lib/core/router/app_navigator.dart');
  var text = file.readAsStringSync();

  if (!text.contains("static const $camel =")) {
    text = text.replaceFirst(
      "static const admin = '/admin';",
      "static const admin = '/admin';\n  static const $camel = '/$snake';",
    );
    stdout.writeln('  ~ app_navigator.dart (path)');
  }

  final goName = 'go${camel[0].toUpperCase()}${camel.substring(1)}';
  if (!text.contains('static void $goName(')) {
    text = text.replaceFirst(
      'static void goAdmin() => go(admin);',
      'static void goAdmin() => go(admin);\n\n  static void $goName() => go($camel);',
    );
    stdout.writeln('  ~ app_navigator.dart (go)');
  }

  file.writeAsStringSync(text);
}

void _wireRoutePermissions(Directory root, String camel) {
  final file = File('${root.path}/lib/core/router/route_permissions.dart');
  var text = file.readAsStringSync();
  if (text.contains('AppNavigator.$camel:')) return;

  text = text.replaceFirst(
    'AppNavigator.admin: AppPermission.adminAccess,',
    'AppNavigator.admin: AppPermission.adminAccess,\n'
        '    AppNavigator.$camel: AppPermission.${camel}View,',
  );
  file.writeAsStringSync(text);
  stdout.writeln('  ~ route_permissions.dart');
}

void _wireRouter(Directory root, String snake, String pascal, String camel) {
  final file = File('${root.path}/lib/core/router/app_router.dart');
  var text = file.readAsStringSync();

  final importLine =
      "import 'package:personal_ideal_web/features/$snake/presentation/pages/${snake}_page.dart';";
  if (!text.contains(importLine)) {
    text = text.replaceFirst(
      "import 'package:personal_ideal_web/features/settings/presentation/pages/settings_page.dart';",
      "import 'package:personal_ideal_web/features/settings/presentation/pages/settings_page.dart';\n$importLine",
    );
    stdout.writeln('  ~ app_router.dart (import)');
  }

  if (!text.contains('AppNavigator.$camel,')) {
    // path: AppNavigator.xxx without checking builder wrongly
  }
  if (!text.contains('const ${pascal}Page()')) {
    text = text.replaceFirst(
      '''GoRoute(
        path: AppNavigator.admin,
        builder: (context, state) => const AdminPage(),
      ),''',
      '''GoRoute(
        path: AppNavigator.admin,
        builder: (context, state) => const AdminPage(),
      ),
      GoRoute(
        path: AppNavigator.$camel,
        builder: (context, state) => const ${pascal}Page(),
      ),''',
    );
    stdout.writeln('  ~ app_router.dart (route)');
  }

  file.writeAsStringSync(text);
}

void _patchDataSourceToUseApiPaths(
  Directory root,
  String snake,
  String pascal,
  String camel,
) {
  final file = File(
    '${root.path}/lib/features/$snake/data/datasources/${snake}_remote_datasource_impl.dart',
  );
  if (!file.existsSync()) return;
  var text = file.readAsStringSync();
  if (text.contains('ApiPaths.$camel')) return;

  if (!text.contains("import 'package:personal_ideal_web/core/network/api_paths.dart';")) {
    text = text.replaceFirst(
      "import 'package:dio/dio.dart';",
      "import 'package:dio/dio.dart';\n"
          "import 'package:personal_ideal_web/core/network/api_paths.dart';",
    );
  }

  text = text.replaceFirst(
    RegExp(r"\n  // TODO: move to ApiPaths when endpoint is final\n"
        r"  static const _basePath = '/[^']+';\n"),
    '\n',
  );
  text = text.replaceAll('_basePath', 'ApiPaths.$camel');
  file.writeAsStringSync(text);
  stdout.writeln('  ~ ${snake}_remote_datasource_impl.dart (ApiPaths)');
}

String _toSnake(String input) {
  final spaced = input
      .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
      .replaceAll(RegExp(r'[\s\-]+'), '_')
      .toLowerCase();
  return spaced.replaceAll(RegExp(r'_+'), '_').replaceAll(RegExp(r'^_|_$'), '');
}

String _toPascal(String snake) {
  return snake
      .split('_')
      .where((p) => p.isNotEmpty)
      .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
      .join();
}

String _toCamel(String snake) {
  final pascal = _toPascal(snake);
  if (pascal.isEmpty) return pascal;
  return '${pascal[0].toLowerCase()}${pascal.substring(1)}';
}

String _entity(String p) => '''
import 'package:equatable/equatable.dart';

class ${p}Entity extends Equatable {
  const ${p}Entity({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  @override
  List<Object?> get props => [id, title];
}
''';

String _repository(String s, String p) => '''
import 'package:personal_ideal_web/features/$s/domain/entities/${s}_entity.dart';

abstract class ${p}Repository {
  Future<${p}Entity> get$p(String id);

  Future<List<${p}Entity>> get${p}List();
}
''';

String _dto(String s, String p) => '''
import 'package:personal_ideal_web/features/$s/domain/entities/${s}_entity.dart';

class ${p}Dto {
  const ${p}Dto({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  factory ${p}Dto.fromJson(Map<String, dynamic> json) {
    return ${p}Dto(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
      };

  ${p}Entity toEntity() => ${p}Entity(
        id: id,
        title: title,
      );
}
''';

String _remoteDs(String s, String p) => '''
import 'package:personal_ideal_web/features/$s/data/models/${s}_dto.dart';

abstract class ${p}RemoteDataSource {
  Future<${p}Dto> fetch$p(String id);

  Future<List<${p}Dto>> fetch${p}List();
}
''';

String _remoteDsImpl(String s, String p) {
  final camel = _toCamel(s);
  return '''
import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/network/api_paths.dart';
import 'package:personal_ideal_web/core/network/models/api_response.dart';
import 'package:personal_ideal_web/features/$s/data/datasources/${s}_remote_datasource.dart';
import 'package:personal_ideal_web/features/$s/data/models/${s}_dto.dart';

class ${p}RemoteDataSourceImpl implements ${p}RemoteDataSource {
  ${p}RemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<${p}Dto> fetch$p(String id) async {
    final response = await _dio.get<dynamic>('\${ApiPaths.$camel}/\$id');
    return ApiResponse.parseObject(
      response.data,
      fromJson: ${p}Dto.fromJson,
    ).requireData();
  }

  @override
  Future<List<${p}Dto>> fetch${p}List() async {
    final response = await _dio.get<dynamic>(ApiPaths.$camel);
    return ApiResponse.parseList(
      response.data,
      fromJson: ${p}Dto.fromJson,
    ).requireData();
  }
}
''';
}

String _repositoryImpl(String s, String p) => '''
import 'package:personal_ideal_web/features/$s/data/datasources/${s}_remote_datasource.dart';
import 'package:personal_ideal_web/features/$s/domain/entities/${s}_entity.dart';
import 'package:personal_ideal_web/features/$s/domain/repositories/${s}_repository.dart';

class ${p}RepositoryImpl implements ${p}Repository {
  ${p}RepositoryImpl({
    required ${p}RemoteDataSource remote,
  }) : _remote = remote;

  final ${p}RemoteDataSource _remote;

  @override
  Future<${p}Entity> get$p(String id) async {
    final dto = await _remote.fetch$p(id);
    return dto.toEntity();
  }

  @override
  Future<List<${p}Entity>> get${p}List() async {
    final list = await _remote.fetch${p}List();
    return list.map((e) => e.toEntity()).toList();
  }
}
''';

String _cubit(String s, String p) => '''
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/features/$s/domain/entities/${s}_entity.dart';
import 'package:personal_ideal_web/features/$s/domain/repositories/${s}_repository.dart';

enum ${p}Status { initial, loading, success, failure }

class ${p}State extends Equatable {
  const ${p}State({
    this.status = ${p}Status.initial,
    this.items = const [],
    this.selected,
    this.errorMessage,
  });

  final ${p}Status status;
  final List<${p}Entity> items;
  final ${p}Entity? selected;
  final String? errorMessage;

  ${p}State copyWith({
    ${p}Status? status,
    List<${p}Entity>? items,
    ${p}Entity? selected,
    String? errorMessage,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return ${p}State(
      status: status ?? this.status,
      items: items ?? this.items,
      selected: clearSelected ? null : (selected ?? this.selected),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, selected, errorMessage];
}

class ${p}Cubit extends Cubit<${p}State> {
  ${p}Cubit(this._repository) : super(const ${p}State());

  final ${p}Repository _repository;

  Future<void> loadList() async {
    emit(state.copyWith(status: ${p}Status.loading, clearError: true));
    try {
      final items = await _repository.get${p}List();
      emit(state.copyWith(status: ${p}Status.success, items: items));
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ${p}Status.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ${p}Status.failure,
          errorMessage: 'Failed to load $s list',
        ),
      );
    }
  }

  Future<void> loadOne(String id) async {
    emit(state.copyWith(status: ${p}Status.loading, clearError: true));
    try {
      final item = await _repository.get$p(id);
      emit(state.copyWith(status: ${p}Status.success, selected: item));
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ${p}Status.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ${p}Status.failure,
          errorMessage: 'Failed to load $s',
        ),
      );
    }
  }
}
''';

String _page(String s, String p) => '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/features/$s/presentation/cubit/${s}_cubit.dart';

class ${p}Page extends StatelessWidget {
  const ${p}Page({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<${p}Cubit>()..loadList(),
      child: const _${p}View(),
    );
  }
}

class _${p}View extends StatelessWidget {
  const _${p}View();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText.title('$p'),
      ),
      body: BlocBuilder<${p}Cubit, ${p}State>(
        builder: (context, state) {
          if (state.status == ${p}Status.loading) {
            return const Center(child: AppLoading());
          }

          if (state.status == ${p}Status.failure) {
            return Center(
              child: AppText.body(state.errorMessage ?? 'Something went wrong'),
            );
          }

          if (state.items.isEmpty) {
            return const Center(
              child: AppText.body('No $s items yet'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            itemCount: state.items.length,
            separatorBuilder: (_, __) => const AppSizedBox.sm(),
            itemBuilder: (context, index) {
              final item = state.items[index];
              return ListTile(
                title: AppText.body(item.title),
                subtitle: AppText.caption(item.id),
              );
            },
          );
        },
      ),
    );
  }
}
''';

String _test(String s, String p) => '''
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/features/$s/domain/entities/${s}_entity.dart';
import 'package:personal_ideal_web/features/$s/domain/repositories/${s}_repository.dart';
import 'package:personal_ideal_web/features/$s/presentation/cubit/${s}_cubit.dart';

class _Fake${p}Repository implements ${p}Repository {
  @override
  Future<${p}Entity> get$p(String id) async {
    return ${p}Entity(id: id, title: 'Demo');
  }

  @override
  Future<List<${p}Entity>> get${p}List() async {
    return const [
      ${p}Entity(id: '1', title: 'One'),
      ${p}Entity(id: '2', title: 'Two'),
    ];
  }
}

void main() {
  test('${p}Cubit loadList success', () async {
    final cubit = ${p}Cubit(_Fake${p}Repository());
    await cubit.loadList();
    expect(cubit.state.status, ${p}Status.success);
    expect(cubit.state.items.length, 2);
    await cubit.close();
  });
}
''';

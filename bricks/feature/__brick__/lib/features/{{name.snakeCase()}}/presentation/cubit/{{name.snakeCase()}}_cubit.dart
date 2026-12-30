import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}_entity.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/domain/repositories/{{name.snakeCase()}}_repository.dart';

enum {{name.pascalCase()}}Status { initial, loading, success, failure }

class {{name.pascalCase()}}State extends Equatable {
  const {{name.pascalCase()}}State({
    this.status = {{name.pascalCase()}}Status.initial,
    this.items = const [],
    this.selected,
    this.errorMessage,
  });

  final {{name.pascalCase()}}Status status;
  final List<{{name.pascalCase()}}Entity> items;
  final {{name.pascalCase()}}Entity? selected;
  final String? errorMessage;

  {{name.pascalCase()}}State copyWith({
    {{name.pascalCase()}}Status? status,
    List<{{name.pascalCase()}}Entity>? items,
    {{name.pascalCase()}}Entity? selected,
    String? errorMessage,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return {{name.pascalCase()}}State(
      status: status ?? this.status,
      items: items ?? this.items,
      selected: clearSelected ? null : (selected ?? this.selected),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, selected, errorMessage];
}

class {{name.pascalCase()}}Cubit extends Cubit<{{name.pascalCase()}}State> {
  {{name.pascalCase()}}Cubit(this._repository)
      : super(const {{name.pascalCase()}}State());

  final {{name.pascalCase()}}Repository _repository;

  Future<void> loadList() async {
    emit(state.copyWith(status: {{name.pascalCase()}}Status.loading, clearError: true));
    try {
      final items = await _repository.get{{name.pascalCase()}}List();
      emit(
        state.copyWith(
          status: {{name.pascalCase()}}Status.success,
          items: items,
        ),
      );
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: {{name.pascalCase()}}Status.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: {{name.pascalCase()}}Status.failure,
          errorMessage: 'Failed to load {{name.snakeCase()}} list',
        ),
      );
    }
  }

  Future<void> loadOne(String id) async {
    emit(state.copyWith(status: {{name.pascalCase()}}Status.loading, clearError: true));
    try {
      final item = await _repository.get{{name.pascalCase()}}(id);
      emit(
        state.copyWith(
          status: {{name.pascalCase()}}Status.success,
          selected: item,
        ),
      );
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: {{name.pascalCase()}}Status.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: {{name.pascalCase()}}Status.failure,
          errorMessage: 'Failed to load {{name.snakeCase()}}',
        ),
      );
    }
  }
}

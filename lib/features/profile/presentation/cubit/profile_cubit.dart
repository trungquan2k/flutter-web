import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/features/profile/domain/entities/profile_entity.dart';
import 'package:personal_ideal_web/features/profile/domain/repositories/profile_repository.dart';

enum ProfileStatus { initial, loading, success, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.items = const [],
    this.selected,
    this.errorMessage,
  });

  final ProfileStatus status;
  final List<ProfileEntity> items;
  final ProfileEntity? selected;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    List<ProfileEntity>? items,
    ProfileEntity? selected,
    String? errorMessage,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      items: items ?? this.items,
      selected: clearSelected ? null : (selected ?? this.selected),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, selected, errorMessage];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());

  final ProfileRepository _repository;

  Future<void> loadList() async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final items = await _repository.getProfileList();
      emit(state.copyWith(status: ProfileStatus.success, items: items));
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Failed to load profile list',
        ),
      );
    }
  }

  Future<void> loadOne(String id) async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final item = await _repository.getProfile(id);
      emit(state.copyWith(status: ProfileStatus.success, selected: item));
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Failed to load profile',
        ),
      );
    }
  }
}

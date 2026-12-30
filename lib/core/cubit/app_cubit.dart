import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/settings/app_settings_repository.dart';

class AppState extends Equatable {
  const AppState({this.themeMode = ThemeMode.dark});

  final ThemeMode themeMode;

  AppState copyWith({ThemeMode? themeMode}) {
    return AppState(themeMode: themeMode ?? this.themeMode);
  }

  @override
  List<Object?> get props => [themeMode];
}

class AppCubit extends Cubit<AppState> {
  AppCubit(this._settings)
      : super(AppState(themeMode: _settings.loadThemeMode()));

  final AppSettingsRepository _settings;

  void setThemeMode(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
    _settings.saveThemeMode(mode);
  }

  void toggleTheme() {
    final next = switch (state.themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    setThemeMode(next);
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/constants/storage_keys.dart';
import '../../core/utils/functions/preference_utils.dart';
import '../../core/utils/functions/service_locator.dart';

part 'app_controller_event.dart';
part 'app_controller_state.dart';

class AppControllerBloc extends Bloc<AppControllerEvent, AppControllerState> {
  AppControllerBloc() : super(const AppControllerState()) {
    on<AppControllerInit>(_onInit);
    on<AppControllerThemeChanged>(_onThemeChanged);
  }

  static AppControllerBloc get(BuildContext context) =>
      context.read<AppControllerBloc>();

  void _onInit(AppControllerInit event, Emitter<AppControllerState> emit) {
    final raw = sl<PreferenceUtils>().getString(StorageKeys.themeMode) ?? 'system';
    emit(state.copyWith(themeMode: _parse(raw)));
  }

  Future<void> _onThemeChanged(
    AppControllerThemeChanged event,
    Emitter<AppControllerState> emit,
  ) async {
    await sl<PreferenceUtils>().setString(StorageKeys.themeMode, event.mode);
    emit(state.copyWith(themeMode: _parse(event.mode)));
  }

  ThemeMode _parse(String mode) {
    return switch (mode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}

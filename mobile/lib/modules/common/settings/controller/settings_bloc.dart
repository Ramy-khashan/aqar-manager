import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/sync/sync_service.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/constants/storage_keys.dart';
import '../../../../core/utils/functions/fcm_service.dart';
import '../../../../core/utils/functions/notification_service.dart';
import '../../../../core/utils/functions/preference_utils.dart';
import '../../../../core/utils/functions/print_state.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/storage/local_db.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(const SettingsState()) {
    on<SettingsStarted>(_onStart);
    on<SettingsThemeSelected>(_onTheme);
    on<SettingsLocaleSelected>(_onLocale);
    on<SettingsLoggedOut>(_onLogout);
    on<SettingsAccountDeleted>(_onDeleteAccount);
    on<SettingsSyncRequested>(_onSync);
    on<SettingsInviteAccepted>(_onAccept);
  }

  static SettingsBloc get(BuildContext context) => context.read<SettingsBloc>();
  final inviteController = TextEditingController();

  void _onStart(SettingsStarted event, Emitter<SettingsState> emit) {
    final queue = sl<LocalDb>().syncQueue;
    emit(state.copyWith(
      pendingCount: queue.length,
      failedCount: queue.values.cast<Map>().where((e) => e['status'] == 'failed').length,
    ));
  }

  Future<void> _onTheme(
    SettingsThemeSelected event,
    Emitter<SettingsState> emit,
  ) async {
    printState('ACTION settings.theme ${event.mode}');
    await sl<PreferenceUtils>().setString(StorageKeys.themeMode, event.mode);
    await AuthApis.updateProfile({'theme_mode': event.mode});
    emit(state.copyWith(pendingTheme: event.mode));
  }

  Future<void> _onLocale(
    SettingsLocaleSelected event,
    Emitter<SettingsState> emit,
  ) async {
    printState('ACTION settings.locale ${event.code}');
    await sl<PreferenceUtils>().setString(StorageKeys.locale, event.code);
    await AuthApis.updateProfile({'preferred_lang': event.code});
    emit(state.copyWith(pendingLocale: event.code));
  }

  Future<void> _onLogout(SettingsLoggedOut event, Emitter<SettingsState> emit) async {
    printState('ACTION settings.logout');
    await sl<NotificationService>().unsubscribe();
    await sl<FcmService>().clearToken();
    await AuthApis.signOut();
    emit(state.copyWith(status: RequestStatus.success, loggedOut: true));
  }

  Future<void> _onDeleteAccount(
    SettingsAccountDeleted event,
    Emitter<SettingsState> emit,
  ) async {
    printState('ACTION settings.deleteAccount');
    emit(state.copyWith(status: RequestStatus.loading, errorMsg: null));
    final result = await AuthApis.deleteAccount();
    await result.fold(
      (err) async =>
          emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) async {
        await sl<NotificationService>().unsubscribe();
        await sl<FcmService>().clearToken();
        await AuthApis.signOut();
        emit(state.copyWith(status: RequestStatus.success, loggedOut: true));
      },
    );
  }

  Future<void> _onSync(SettingsSyncRequested event, Emitter<SettingsState> emit) async {
    printState('ACTION settings.sync');
    await sl<SyncService>().flush();
    add(const SettingsStarted());
  }

  Future<void> _onAccept(
    SettingsInviteAccepted event,
    Emitter<SettingsState> emit,
  ) async {
    printState('ACTION settings.acceptInvite');
  }

  @override
  Future<void> close() {
    inviteController.dispose();
    return super.close();
  }
}

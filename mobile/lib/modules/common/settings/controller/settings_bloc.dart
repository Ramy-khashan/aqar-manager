import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/sync/sync_service.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/notification_service.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/storage/local_db.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(const SettingsState()) {
    on<SettingsStarted>(_onStart);
    on<SettingsThemeSelected>((e, emit) => emit(state.copyWith(pendingTheme: e.mode)));
    on<SettingsLocaleSelected>((e, emit) => emit(state.copyWith(pendingLocale: e.code)));
    on<SettingsLoggedOut>(_onLogout);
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

  Future<void> _onLogout(SettingsLoggedOut event, Emitter<SettingsState> emit) async {
    await sl<NotificationService>().unsubscribe();
    await AuthApis.signOut();
    emit(state.copyWith(status: RequestStatus.success, loggedOut: true));
  }

  Future<void> _onSync(SettingsSyncRequested event, Emitter<SettingsState> emit) async {
    await sl<SyncService>().flush();
    add(const SettingsStarted());
  }

  Future<void> _onAccept(
    SettingsInviteAccepted event,
    Emitter<SettingsState> emit,
  ) async {
    // handled via TeamApis in event from dedicated screen
  }

  @override
  Future<void> close() {
    inviteController.dispose();
    return super.close();
  }
}

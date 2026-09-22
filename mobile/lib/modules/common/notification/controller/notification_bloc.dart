import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/model/app_models.dart';
import '../../../../core/repository/apis/notification_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../navbar/controller/navbar_refresh.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc() : super(const NotificationState()) {
    on<NotificationLoaded>(_onLoad);
    on<NotificationMarkAllRead>(_onMark);
    on<NotificationOpened>(_onOpen);
  }

  static NotificationBloc get(BuildContext context) =>
      context.read<NotificationBloc>();

  Future<void> _onLoad(
    NotificationLoaded event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await NotificationApis.list();
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
    );
  }

  Future<void> _onMark(
    NotificationMarkAllRead event,
    Emitter<NotificationState> emit,
  ) async {
    await NotificationApis.markAllRead();
    NavbarRefresh.reload(resetToHome: false, reloadData: false);
    add(const NotificationLoaded());
  }

  Future<void> _onOpen(
    NotificationOpened event,
    Emitter<NotificationState> emit,
  ) async {
    await NotificationApis.markRead(event.id);
    NavbarRefresh.reload(resetToHome: false, reloadData: false);
    add(const NotificationLoaded());
  }
}

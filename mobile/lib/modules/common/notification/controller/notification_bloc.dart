import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/model/app_models.dart';
import '../../../../core/repository/apis/notification_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc() : super(const NotificationState()) {
    on<NotificationLoaded>(_onLoad);
    on<NotificationMarkAllRead>(_onMark);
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
    add(const NotificationLoaded());
  }
}

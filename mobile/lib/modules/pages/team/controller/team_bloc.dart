import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/model/app_models.dart';
import '../../../../core/repository/apis/team_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/session_service.dart';

part 'team_event.dart';
part 'team_state.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc() : super(const TeamState()) {
    on<TeamLoaded>(_onLoad);
    on<TeamInviteAccepted>(_onAccept);
  }

  static TeamBloc get(BuildContext context) => context.read<TeamBloc>();
  final tokenController = TextEditingController();

  Future<void> _onLoad(TeamLoaded event, Emitter<TeamState> emit) async {
    final orgId = sl<SessionService>().organization?.id;
    if (orgId == null) {
      emit(state.copyWith(status: RequestStatus.success, members: []));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await TeamApis.members(orgId);
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (items) => emit(state.copyWith(status: RequestStatus.success, members: items)),
    );
  }

  Future<void> _onAccept(TeamInviteAccepted event, Emitter<TeamState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final token = parseInviteToken(event.token);
    if (token.isEmpty) {
      emit(state.copyWith(status: RequestStatus.failed, errorMsg: 'validation_required'));
      return;
    }
    final result = await TeamApis.accept(token);
    await result.fold(
      (err) async => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) async {
        emit(state.copyWith(status: RequestStatus.success));
        add(const TeamLoaded());
      },
    );
  }

  @override
  Future<void> close() {
    tokenController.dispose();
    return super.close();
  }
}

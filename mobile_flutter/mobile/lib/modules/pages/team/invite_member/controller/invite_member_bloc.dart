import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/model/app_models.dart';
import '../../../../../core/repository/apis/property_apis.dart';
import '../../../../../core/repository/apis/team_apis.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../../../../core/utils/functions/session_service.dart';

part 'invite_member_event.dart';
part 'invite_member_state.dart';

class InviteMemberBloc extends Bloc<InviteMemberEvent, InviteMemberState> {
  InviteMemberBloc() : super(const InviteMemberState()) {
    on<InviteStarted>(_onStart);
    on<InviteLevelChanged>((e, emit) => emit(state.copyWith(level: e.level)));
    on<InvitePropertyToggled>(_onToggle);
    on<InviteSubmitted>(_onSubmit);
  }

  static InviteMemberBloc get(BuildContext context) => context.read<InviteMemberBloc>();
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  /// Free text: «مهندس كهرباء», «عامل نظافة». Carries no permissions.
  final jobTitleController = TextEditingController();

  /// Levels the current user is allowed to hand out.
  List<AccessLevel> get invitableLevels {
    final mine = sl<SessionService>().level;
    if (mine == null) return const [];
    return AccessLevel.values.where((l) {
      if (l == AccessLevel.owner) return false;
      // A supervisor cannot create a peer or a boss.
      if (mine == AccessLevel.supervisor) {
        return l != AccessLevel.manager && l != AccessLevel.supervisor;
      }
      return mine.seesWholeOrg;
    }).toList();
  }

  Future<void> _onStart(InviteStarted event, Emitter<InviteMemberState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await PropertyApis.list();
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (items) => emit(state.copyWith(status: RequestStatus.init, properties: items)),
    );
  }

  void _onToggle(InvitePropertyToggled event, Emitter<InviteMemberState> emit) {
    final next = state.selected.toSet();
    if (!next.remove(event.propertyId)) next.add(event.propertyId);
    emit(state.copyWith(selected: next));
  }

  Future<void> _onSubmit(InviteSubmitted event, Emitter<InviteMemberState> emit) async {
    if (!formKey.currentState!.validate()) return;

    final orgId = sl<SessionService>().orgId;
    if (orgId == null) {
      emit(state.copyWith(status: RequestStatus.failed, errorMsg: 'error_generic'));
      return;
    }
    if (state.needsProperties && state.selected.isEmpty) {
      emit(
        state.copyWith(
          status: RequestStatus.failed,
          errorMsg: 'invite_pick_property',
        ),
      );
      return;
    }

    emit(state.copyWith(status: RequestStatus.loading));
    final result = await TeamApis.invite(
      orgId: orgId,
      email: emailController.text.trim(),
      level: state.level,
      jobTitle: jobTitleController.text.trim(),
      propertyIds: state.needsProperties ? state.selected.toList() : const [],
    );
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (data) => emit(
        state.copyWith(
          status: RequestStatus.success,
          inviteToken: data['token']?.toString(),
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    emailController.dispose();
    jobTitleController.dispose();
    return super.close();
  }
}

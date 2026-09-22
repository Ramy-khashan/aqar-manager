import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/model/app_models.dart';
import '../../../../../core/repository/apis/property_apis.dart';
import '../../../../../core/repository/apis/team_apis.dart';
import '../../../../../core/utils/constants/app_enums.dart';

part 'invite_member_event.dart';
part 'invite_member_state.dart';

class InviteMemberBloc extends Bloc<InviteMemberEvent, InviteMemberState> {
  InviteMemberBloc() : super(const InviteMemberState()) {
    on<InviteStarted>(_onStart);
    on<InviteRoleChanged>((e, emit) => emit(state.copyWith(role: e.role)));
    on<InviteScopeChanged>(_onScope);
    on<InvitePropertyChanged>(
      (e, emit) => emit(state.copyWith(propertyId: e.propertyId)),
    );
    on<InviteSubmitted>(_onSubmit);
  }

  static InviteMemberBloc get(BuildContext context) => context.read<InviteMemberBloc>();
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final specialtyController = TextEditingController();

  Future<void> _onStart(InviteStarted event, Emitter<InviteMemberState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await PropertyApis.list();
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (items) => emit(
        state.copyWith(status: RequestStatus.init, properties: items),
      ),
    );
  }

  void _onScope(InviteScopeChanged event, Emitter<InviteMemberState> emit) {
    emit(
      state.copyWith(
        scopeAll: event.allProperties,
        clearProperty: event.allProperties,
      ),
    );
  }

  Future<void> _onSubmit(InviteSubmitted event, Emitter<InviteMemberState> emit) async {
    if (!formKey.currentState!.validate()) return;
    if (!state.scopeAll && (state.propertyId == null || state.propertyId!.isEmpty)) {
      emit(state.copyWith(status: RequestStatus.failed, errorMsg: 'invite_pick_property'));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await TeamApis.invite(
      email: emailController.text.trim(),
      role: state.role,
      specialty: specialtyController.text.trim(),
      propertyId: state.scopeAll ? null : state.propertyId,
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
    specialtyController.dispose();
    return super.close();
  }
}

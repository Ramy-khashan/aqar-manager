import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/repository/apis/team_apis.dart';
import '../../../../../core/utils/constants/app_enums.dart';

part 'invite_member_event.dart';
part 'invite_member_state.dart';

class InviteMemberBloc extends Bloc<InviteMemberEvent, InviteMemberState> {
  InviteMemberBloc() : super(const InviteMemberState()) {
    on<InviteRoleChanged>((e, emit) => emit(state.copyWith(role: e.role)));
    on<InviteSubmitted>(_onSubmit);
  }

  static InviteMemberBloc get(BuildContext context) => context.read<InviteMemberBloc>();
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final specialtyController = TextEditingController();

  Future<void> _onSubmit(InviteSubmitted event, Emitter<InviteMemberState> emit) async {
    if (!formKey.currentState!.validate()) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await TeamApis.invite(
      email: emailController.text.trim(),
      role: state.role,
      specialty: specialtyController.text.trim(),
    );
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) => emit(state.copyWith(status: RequestStatus.success)),
    );
  }

  @override
  Future<void> close() {
    emailController.dispose();
    specialtyController.dispose();
    return super.close();
  }
}

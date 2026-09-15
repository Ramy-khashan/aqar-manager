import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';

part 'forget_password_event.dart';
part 'forget_password_state.dart';

class ForgetPasswordBloc extends Bloc<ForgetPasswordEvent, ForgetPasswordState> {
  ForgetPasswordBloc() : super(const ForgetPasswordState()) {
    on<ForgetPasswordSubmitted>(_onSubmit);
  }

  static ForgetPasswordBloc get(BuildContext context) =>
      context.read<ForgetPasswordBloc>();

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  Future<void> _onSubmit(
    ForgetPasswordSubmitted event,
    Emitter<ForgetPasswordState> emit,
  ) async {
    if (!formKey.currentState!.validate()) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await AuthApis.resetPassword(emailController.text.trim());
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) => emit(state.copyWith(status: RequestStatus.success)),
    );
  }

  @override
  Future<void> close() {
    emailController.dispose();
    return super.close();
  }
}

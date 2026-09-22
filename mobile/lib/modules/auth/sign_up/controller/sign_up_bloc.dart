import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/fcm_service.dart';
import '../../../../core/utils/functions/service_locator.dart';

part 'sign_up_event.dart';
part 'sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc() : super(const SignUpState()) {
    on<SignUpSubmitted>(_onSubmit);
  }

  static SignUpBloc get(BuildContext context) => context.read<SignUpBloc>();

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  Future<void> _onSubmit(SignUpSubmitted event, Emitter<SignUpState> emit) async {
    if (!formKey.currentState!.validate()) {
      emit(state.copyWith(autoValidate: AutovalidateMode.always));
      return;
    }
    if (passwordController.text != confirmController.text) {
      emit(state.copyWith(status: RequestStatus.failed, errorMsg: 'validation_password_match'));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading, errorMsg: null));
    final result = await AuthApis.signUp(
      fullName: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      phone: phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
    );
    await result.fold(
      (err) async => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) async {
        await sl<FcmService>().syncToken();
        emit(state.copyWith(status: RequestStatus.success));
      },
    );
  }

  @override
  Future<void> close() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    return super.close();
  }
}

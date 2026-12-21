import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/repository/apis/notification_apis.dart';
import '../../../../core/sync/sync_service.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/fcm_service.dart';
import '../../../../core/utils/functions/notification_service.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/session_service.dart';

part 'sign_in_event.dart';
part 'sign_in_state.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc() : super(const SignInState()) {
    on<SignInSubmitted>(_onSubmit);
    on<SignInConfirmationResent>(_onResend);
  }

  static SignInBloc get(BuildContext context) => context.read<SignInBloc>();

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> _onSubmit(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    if (!formKey.currentState!.validate()) {
      emit(state.copyWith(autoValidate: AutovalidateMode.always));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading, errorMsg: null));
    final result = await AuthApis.signIn(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
    await result.fold(
      (err) async => emit(
        state.copyWith(
          status: RequestStatus.failed,
          errorMsg: err,
          needsConfirmation: err == 'error_confirm_email',
        ),
      ),
      (_) async {
        final org = await AuthApis.loadOrganization();
        await NotificationApis.checkDeadlines();
        await sl<NotificationService>().subscribe();
        await sl<FcmService>().syncToken();
        await sl<SyncService>().start();
        emit(
          state.copyWith(
            status: RequestStatus.success,
            hasOrg: org != null || sl<SessionService>().organization != null,
          ),
        );
      },
    );
  }

  Future<void> _onResend(
    SignInConfirmationResent event,
    Emitter<SignInState> emit,
  ) async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      emit(state.copyWith(autoValidate: AutovalidateMode.always));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading, errorMsg: null));
    final result = await AuthApis.resendConfirmation(email);
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) => emit(
        state.copyWith(
          status: RequestStatus.init,
          errorMsg: 'confirmation_resent',
          needsConfirmation: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}

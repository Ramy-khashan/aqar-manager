part of 'sign_in_bloc.dart';

class SignInState extends Equatable {
  const SignInState({
    this.status = RequestStatus.init,
    this.autoValidate = AutovalidateMode.disabled,
    this.errorMsg,
    this.hasOrg = false,
    this.needsConfirmation = false,
  });

  final RequestStatus status;
  final AutovalidateMode autoValidate;
  final String? errorMsg;
  final bool hasOrg;
  final bool needsConfirmation;

  SignInState copyWith({
    RequestStatus? status,
    AutovalidateMode? autoValidate,
    String? errorMsg,
    bool? hasOrg,
    bool? needsConfirmation,
  }) {
    return SignInState(
      status: status ?? this.status,
      autoValidate: autoValidate ?? this.autoValidate,
      errorMsg: errorMsg,
      hasOrg: hasOrg ?? this.hasOrg,
      needsConfirmation: needsConfirmation ?? this.needsConfirmation,
    );
  }

  @override
  List<Object?> get props =>
      [status, autoValidate, errorMsg, hasOrg, needsConfirmation];
}

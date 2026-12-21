part of 'sign_up_bloc.dart';

class SignUpState extends Equatable {
  const SignUpState({
    this.status = RequestStatus.init,
    this.autoValidate = AutovalidateMode.disabled,
    this.errorMsg,
  });
  final RequestStatus status;
  final AutovalidateMode autoValidate;
  final String? errorMsg;

  SignUpState copyWith({
    RequestStatus? status,
    AutovalidateMode? autoValidate,
    String? errorMsg,
  }) {
    return SignUpState(
      status: status ?? this.status,
      autoValidate: autoValidate ?? this.autoValidate,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, autoValidate, errorMsg];
}

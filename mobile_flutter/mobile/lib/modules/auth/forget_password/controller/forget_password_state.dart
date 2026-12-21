part of 'forget_password_bloc.dart';

class ForgetPasswordState extends Equatable {
  const ForgetPasswordState({
    this.status = RequestStatus.init,
    this.errorMsg,
  });
  final RequestStatus status;
  final String? errorMsg;

  ForgetPasswordState copyWith({RequestStatus? status, String? errorMsg}) {
    return ForgetPasswordState(
      status: status ?? this.status,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, errorMsg];
}

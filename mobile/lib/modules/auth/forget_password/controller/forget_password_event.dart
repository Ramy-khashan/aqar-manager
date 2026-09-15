part of 'forget_password_bloc.dart';

abstract class ForgetPasswordEvent extends Equatable {
  const ForgetPasswordEvent();
  @override
  List<Object?> get props => [];
}

class ForgetPasswordSubmitted extends ForgetPasswordEvent {
  const ForgetPasswordSubmitted();
}

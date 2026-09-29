part of 'sign_in_bloc.dart';

abstract class SignInEvent extends Equatable {
  const SignInEvent();
  @override
  List<Object?> get props => [];
}

class SignInSubmitted extends SignInEvent {
  const SignInSubmitted();
}

class SignInConfirmationResent extends SignInEvent {
  const SignInConfirmationResent();
}

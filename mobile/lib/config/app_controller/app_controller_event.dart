part of 'app_controller_bloc.dart';

abstract class AppControllerEvent extends Equatable {
  const AppControllerEvent();
  @override
  List<Object?> get props => [];
}

class AppControllerInit extends AppControllerEvent {
  const AppControllerInit();
}

class AppControllerThemeChanged extends AppControllerEvent {
  const AppControllerThemeChanged(this.mode);
  final String mode;
  @override
  List<Object?> get props => [mode];
}

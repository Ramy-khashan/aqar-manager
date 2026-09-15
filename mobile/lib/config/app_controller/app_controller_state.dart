part of 'app_controller_bloc.dart';

class AppControllerState extends Equatable {
  const AppControllerState({this.themeMode = ThemeMode.system});
  final ThemeMode themeMode;

  AppControllerState copyWith({ThemeMode? themeMode}) {
    return AppControllerState(themeMode: themeMode ?? this.themeMode);
  }

  @override
  List<Object?> get props => [themeMode];
}

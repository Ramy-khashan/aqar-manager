part of 'settings_bloc.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

class SettingsThemeSelected extends SettingsEvent {
  const SettingsThemeSelected(this.mode);
  final String mode;
  @override
  List<Object?> get props => [mode];
}

class SettingsLocaleSelected extends SettingsEvent {
  const SettingsLocaleSelected(this.code);
  final String code;
  @override
  List<Object?> get props => [code];
}

class SettingsLoggedOut extends SettingsEvent {
  const SettingsLoggedOut();
}

class SettingsAccountDeleted extends SettingsEvent {
  const SettingsAccountDeleted();
}

class SettingsSyncRequested extends SettingsEvent {
  const SettingsSyncRequested();
}

class SettingsInviteAccepted extends SettingsEvent {
  const SettingsInviteAccepted(this.token);
  final String token;
  @override
  List<Object?> get props => [token];
}

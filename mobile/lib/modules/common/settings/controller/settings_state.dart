part of 'settings_bloc.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.status = RequestStatus.init,
    this.pendingTheme,
    this.pendingLocale,
    this.loggedOut = false,
    this.errorMsg,
    this.pendingCount = 0,
    this.failedCount = 0,
  });

  final RequestStatus status;
  final String? pendingTheme;
  final String? pendingLocale;
  final bool loggedOut;
  final String? errorMsg;
  final int pendingCount;
  final int failedCount;

  SettingsState copyWith({
    RequestStatus? status,
    String? pendingTheme,
    String? pendingLocale,
    bool? loggedOut,
    String? errorMsg,
    int? pendingCount,
    int? failedCount,
  }) {
    return SettingsState(
      status: status ?? this.status,
      pendingTheme: pendingTheme ?? this.pendingTheme,
      pendingLocale: pendingLocale ?? this.pendingLocale,
      loggedOut: loggedOut ?? this.loggedOut,
      errorMsg: errorMsg,
      pendingCount: pendingCount ?? this.pendingCount,
      failedCount: failedCount ?? this.failedCount,
    );
  }

  @override
  List<Object?> get props =>
      [status, pendingTheme, pendingLocale, loggedOut, errorMsg, pendingCount, failedCount];
}

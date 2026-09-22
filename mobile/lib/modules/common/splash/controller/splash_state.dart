part of 'splash_bloc.dart';

class SplashState extends Equatable {
  const SplashState({
    this.isDoneSplash = false,
    this.isOnboarded = false,
    this.isLoggedIn = false,
    this.hasOrg = false,
    this.forceUpdate = false,
    this.maintenance = false,
    this.updateMessage = '',
    this.updateLink,
    this.maintenanceMessage = '',
  });

  final bool isDoneSplash;
  final bool isOnboarded;
  final bool isLoggedIn;
  final bool hasOrg;
  final bool forceUpdate;
  final bool maintenance;
  final String updateMessage;
  final String? updateLink;
  final String maintenanceMessage;

  SplashState copyWith({
    bool? isDoneSplash,
    bool? isOnboarded,
    bool? isLoggedIn,
    bool? hasOrg,
    bool? forceUpdate,
    bool? maintenance,
    String? updateMessage,
    String? updateLink,
    String? maintenanceMessage,
  }) {
    return SplashState(
      isDoneSplash: isDoneSplash ?? this.isDoneSplash,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      hasOrg: hasOrg ?? this.hasOrg,
      forceUpdate: forceUpdate ?? this.forceUpdate,
      maintenance: maintenance ?? this.maintenance,
      updateMessage: updateMessage ?? this.updateMessage,
      updateLink: updateLink ?? this.updateLink,
      maintenanceMessage: maintenanceMessage ?? this.maintenanceMessage,
    );
  }

  @override
  List<Object?> get props => [
        isDoneSplash,
        isOnboarded,
        isLoggedIn,
        hasOrg,
        forceUpdate,
        maintenance,
        updateMessage,
        updateLink,
        maintenanceMessage,
      ];
}

part of 'splash_bloc.dart';

class SplashState extends Equatable {
  const SplashState({
    this.isDoneSplash = false,
    this.isOnboarded = false,
    this.isLoggedIn = false,
    this.hasOrg = false,
  });

  final bool isDoneSplash;
  final bool isOnboarded;
  final bool isLoggedIn;
  final bool hasOrg;

  SplashState copyWith({
    bool? isDoneSplash,
    bool? isOnboarded,
    bool? isLoggedIn,
    bool? hasOrg,
  }) {
    return SplashState(
      isDoneSplash: isDoneSplash ?? this.isDoneSplash,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      hasOrg: hasOrg ?? this.hasOrg,
    );
  }

  @override
  List<Object?> get props => [isDoneSplash, isOnboarded, isLoggedIn, hasOrg];
}

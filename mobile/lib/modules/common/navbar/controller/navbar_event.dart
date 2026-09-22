part of 'navbar_bloc.dart';

abstract class NavbarEvent extends Equatable {
  const NavbarEvent();
  @override
  List<Object?> get props => [];
}

class NavbarStarted extends NavbarEvent {
  const NavbarStarted();
}

class NavbarTabChanged extends NavbarEvent {
  const NavbarTabChanged(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

class NavbarConnectivityChanged extends NavbarEvent {
  const NavbarConnectivityChanged(this.result);
  final List<ConnectivityResult> result;
  @override
  List<Object?> get props => [result];
}

class NavbarRefreshRequested extends NavbarEvent {
  const NavbarRefreshRequested({this.resetToHome = true});
  final bool resetToHome;
  @override
  List<Object?> get props => [resetToHome];
}

class NavbarSyncCountChanged extends NavbarEvent {
  const NavbarSyncCountChanged(this.count);
  final int count;
  @override
  List<Object?> get props => [count];
}

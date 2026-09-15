part of 'team_bloc.dart';

abstract class TeamEvent extends Equatable {
  const TeamEvent();
  @override
  List<Object?> get props => [];
}

class TeamLoaded extends TeamEvent {
  const TeamLoaded();
}

class TeamInviteAccepted extends TeamEvent {
  const TeamInviteAccepted(this.token);
  final String token;
  @override
  List<Object?> get props => [token];
}

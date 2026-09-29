part of 'invite_member_bloc.dart';

abstract class InviteMemberEvent extends Equatable {
  const InviteMemberEvent();
  @override
  List<Object?> get props => [];
}

class InviteStarted extends InviteMemberEvent {
  const InviteStarted();
}

class InviteLevelChanged extends InviteMemberEvent {
  const InviteLevelChanged(this.level);
  final AccessLevel level;
  @override
  List<Object?> get props => [level];
}

class InvitePropertyToggled extends InviteMemberEvent {
  const InvitePropertyToggled(this.propertyId);
  final String propertyId;
  @override
  List<Object?> get props => [propertyId];
}

class InviteSubmitted extends InviteMemberEvent {
  const InviteSubmitted();
}

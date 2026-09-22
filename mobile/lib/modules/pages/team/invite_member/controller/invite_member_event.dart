part of 'invite_member_bloc.dart';

abstract class InviteMemberEvent extends Equatable {
  const InviteMemberEvent();
  @override
  List<Object?> get props => [];
}

class InviteStarted extends InviteMemberEvent {
  const InviteStarted();
}

class InviteRoleChanged extends InviteMemberEvent {
  const InviteRoleChanged(this.role);
  final String role;
  @override
  List<Object?> get props => [role];
}

class InviteScopeChanged extends InviteMemberEvent {
  const InviteScopeChanged({required this.allProperties});
  final bool allProperties;
  @override
  List<Object?> get props => [allProperties];
}

class InvitePropertyChanged extends InviteMemberEvent {
  const InvitePropertyChanged(this.propertyId);
  final String? propertyId;
  @override
  List<Object?> get props => [propertyId];
}

class InviteSubmitted extends InviteMemberEvent {
  const InviteSubmitted();
}

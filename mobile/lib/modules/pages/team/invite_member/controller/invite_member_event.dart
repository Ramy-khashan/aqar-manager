part of 'invite_member_bloc.dart';

abstract class InviteMemberEvent extends Equatable {
  const InviteMemberEvent();
  @override
  List<Object?> get props => [];
}

class InviteRoleChanged extends InviteMemberEvent {
  const InviteRoleChanged(this.role);
  final String role;
  @override
  List<Object?> get props => [role];
}

class InviteSubmitted extends InviteMemberEvent {
  const InviteSubmitted();
}

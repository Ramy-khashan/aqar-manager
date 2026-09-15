part of 'invite_member_bloc.dart';

class InviteMemberState extends Equatable {
  const InviteMemberState({
    this.status = RequestStatus.init,
    this.role = 'SPECIALIST',
    this.errorMsg,
  });
  final RequestStatus status;
  final String role;
  final String? errorMsg;
  InviteMemberState copyWith({RequestStatus? status, String? role, String? errorMsg}) {
    return InviteMemberState(
      status: status ?? this.status,
      role: role ?? this.role,
      errorMsg: errorMsg,
    );
  }
  @override
  List<Object?> get props => [status, role, errorMsg];
}

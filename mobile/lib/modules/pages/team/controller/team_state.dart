part of 'team_bloc.dart';

class TeamState extends Equatable {
  const TeamState({
    this.status = RequestStatus.init,
    this.members = const [],
    this.errorMsg,
  });
  final RequestStatus status;
  final List<MemberModel> members;
  final String? errorMsg;
  TeamState copyWith({
    RequestStatus? status,
    List<MemberModel>? members,
    String? errorMsg,
  }) {
    return TeamState(
      status: status ?? this.status,
      members: members ?? this.members,
      errorMsg: errorMsg,
    );
  }
  @override
  List<Object?> get props => [status, members, errorMsg];
}

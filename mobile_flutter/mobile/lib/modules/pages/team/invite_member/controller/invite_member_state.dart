part of 'invite_member_bloc.dart';

class InviteMemberState extends Equatable {
  const InviteMemberState({
    this.status = RequestStatus.init,
    this.level = AccessLevel.worker,
    this.selected = const {},
    this.properties = const [],
    this.inviteToken,
    this.errorMsg,
  });

  final RequestStatus status;
  final AccessLevel level;

  /// Properties this member will be seated on.
  final Set<String> selected;
  final List<PropertyModel> properties;
  final String? inviteToken;
  final String? errorMsg;

  /// Managers see the whole org, so there is nothing to pick.
  bool get needsProperties => !level.seesWholeOrg;

  InviteMemberState copyWith({
    RequestStatus? status,
    AccessLevel? level,
    Set<String>? selected,
    List<PropertyModel>? properties,
    String? inviteToken,
    String? errorMsg,
  }) {
    return InviteMemberState(
      status: status ?? this.status,
      level: level ?? this.level,
      selected: selected ?? this.selected,
      properties: properties ?? this.properties,
      inviteToken: inviteToken ?? this.inviteToken,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props =>
      [status, level, selected, properties, inviteToken, errorMsg];
}

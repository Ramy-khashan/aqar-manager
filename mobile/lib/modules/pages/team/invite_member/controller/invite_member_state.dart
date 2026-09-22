part of 'invite_member_bloc.dart';

class InviteMemberState extends Equatable {
  const InviteMemberState({
    this.status = RequestStatus.init,
    this.role = 'SPECIALIST',
    this.scopeAll = true,
    this.propertyId,
    this.properties = const [],
    this.inviteToken,
    this.errorMsg,
  });

  final RequestStatus status;
  final String role;
  final bool scopeAll;
  final String? propertyId;
  final List<PropertyModel> properties;
  final String? inviteToken;
  final String? errorMsg;

  InviteMemberState copyWith({
    RequestStatus? status,
    String? role,
    bool? scopeAll,
    String? propertyId,
    bool clearProperty = false,
    List<PropertyModel>? properties,
    String? inviteToken,
    String? errorMsg,
  }) {
    return InviteMemberState(
      status: status ?? this.status,
      role: role ?? this.role,
      scopeAll: scopeAll ?? this.scopeAll,
      propertyId: clearProperty ? null : (propertyId ?? this.propertyId),
      properties: properties ?? this.properties,
      inviteToken: inviteToken ?? this.inviteToken,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props =>
      [status, role, scopeAll, propertyId, properties, inviteToken, errorMsg];
}

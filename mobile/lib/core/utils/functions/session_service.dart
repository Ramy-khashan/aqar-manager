import '../../model/app_models.dart';

class PropertyPermission {
  const PropertyPermission({
    required this.propertyId,
    this.canView = true,
    this.canEdit = false,
    this.canAddExpense = false,
    this.canMarkTaskDone = false,
    this.canInviteOthers = false,
    this.canViewStatistics = false,
    this.canAddNotes = false,
  });

  final String? propertyId;
  final bool canView;
  final bool canEdit;
  final bool canAddExpense;
  final bool canMarkTaskDone;
  final bool canInviteOthers;
  final bool canViewStatistics;
  final bool canAddNotes;

  factory PropertyPermission.fromMap(Map<String, dynamic> map) {
    return PropertyPermission(
      propertyId: map['property_id']?.toString() ?? map['propertyId']?.toString(),
      canView: map['can_view'] == true,
      canEdit: map['can_edit'] == true,
      canAddExpense: map['can_add_expense'] == true,
      canMarkTaskDone: map['can_mark_task_done'] == true,
      canInviteOthers: map['can_invite_others'] == true,
      canViewStatistics: map['can_view_statistics'] == true,
      canAddNotes: map['can_add_notes'] == true,
    );
  }
}

class SessionService {
  UserModel? user;
  OrganizationModel? organization;
  List<PropertyPermission> permissions = const [];
  bool writesBlocked = false;

  bool get isLoggedIn => user != null;

  String? get role => organization?.myRole;

  bool get isOwner =>
      organization?.isOwner == true || organization?.ownerId == user?.id;

  bool get isPropertyOwner => organization?.isPropertyOwner == true;

  bool get isSupervisor => organization?.isSupervisor == true;

  bool get isSpecialist => organization?.isSpecialist == true;

  bool get canCreateOrg => isLoggedIn && organization == null;

  bool get canEditOrg => isOwner;

  bool get canEdit => !isPropertyOwner && (isOwner || isSupervisor);

  bool get canAddExpense =>
      !isPropertyOwner && (isOwner || isSupervisor || isSpecialist);

  bool get canMarkTaskDone =>
      !isPropertyOwner && (isOwner || isSupervisor || isSpecialist);

  bool get canInvite => isOwner || isSupervisor;

  bool get canViewStatistics => isOwner || isPropertyOwner || isSupervisor;

  bool get canAddNotes => isOwner || isSupervisor || isPropertyOwner;

  bool get isReadOnly => isPropertyOwner;

  bool get canViewTeam => isOwner || isSupervisor;

  bool canInviteRole(String role) => canInvite && role != 'OWNER';

  bool canEditProperty(String? propertyId) {
    if (isOwner) return true;
    if (isPropertyOwner) return false;
    return _flag(propertyId, (p) => p.canEdit, canEdit);
  }

  bool canAddExpenseOn(String? propertyId) {
    if (isOwner) return true;
    if (isPropertyOwner) return false;
    return _flag(propertyId, (p) => p.canAddExpense, canAddExpense);
  }

  bool canMarkTaskDoneOn(String? propertyId) {
    if (isOwner) return true;
    if (isPropertyOwner) return false;
    return _flag(propertyId, (p) => p.canMarkTaskDone, canMarkTaskDone);
  }

  bool canAddNotesOn(String? propertyId) {
    if (isOwner) return true;
    return _flag(propertyId, (p) => p.canAddNotes, canAddNotes);
  }

  bool _flag(
    String? propertyId,
    bool Function(PropertyPermission p) pick,
    bool fallback,
  ) {
    final match = permissions.where((p) => p.propertyId == propertyId).toList();
    if (match.isNotEmpty) return pick(match.first);
    final orgWide = permissions.where((p) => p.propertyId == null).toList();
    if (orgWide.isNotEmpty) return pick(orgWide.first);
    return fallback;
  }

  void clear() {
    user = null;
    organization = null;
    permissions = const [];
    writesBlocked = false;
  }
}

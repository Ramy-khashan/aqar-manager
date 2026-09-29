import '../../model/app_models.dart';

/// What the signed-in user is allowed to do, and where.
///
/// Two inputs only: the access level in the selected org, and the set of
/// properties they sit on. Owners and managers skip the property set entirely.
///
/// Everything here mirrors `can_do()` in the migration. The database is the
/// authority — this exists so the UI does not offer buttons that would fail.
class SessionService {
  UserModel? user;

  /// Every org the user belongs to. A person can run more than one company.
  List<OrganizationModel> orgs = const [];

  /// The org currently being viewed.
  OrganizationModel? organization;

  /// Properties this user was explicitly put on. Empty for owners/managers,
  /// who see the whole org.
  Set<String> assignedPropertyIds = const {};

  bool writesBlocked = false;

  bool get isLoggedIn => user != null;

  AccessLevel? get level => organization?.level;

  String? get orgId => organization?.id;

  String? get jobTitle => organization?.jobTitle;

  bool get hasOrg => organization != null;

  bool get canCreateOrg => isLoggedIn;

  bool get hasMultipleOrgs => orgs.length > 1;

  void selectOrg(String id) {
    final match = orgs.where((o) => o.id == id);
    if (match.isNotEmpty) organization = match.first;
  }

  // --- level shortcuts ------------------------------------------------------

  bool get isOwner => level == AccessLevel.owner;
  bool get isManager => level == AccessLevel.manager;
  bool get isSupervisor => level == AccessLevel.supervisor;
  bool get isAccountant => level == AccessLevel.accountant;
  bool get isWorker => level == AccessLevel.worker;
  bool get isClient => level == AccessLevel.client;

  bool get canEditOrg => isOwner || isManager;
  bool get canDeleteOrg => isOwner;
  bool get canCreateProperty => (level?.seesWholeOrg ?? false) && !writesBlocked;
  bool get canViewTeam => level?.canInvite ?? false;
  bool get canInvite => (level?.canInvite ?? false) && !writesBlocked;
  bool get canViewStatistics => level?.canViewStatistics ?? false;
  bool get isReadOnly => level?.isReadOnly ?? true;

  // --- per-property ---------------------------------------------------------

  /// Owners and managers see everything in the org. Everyone else needs a seat.
  bool canSee(String? propertyId) {
    if (level == null) return false;
    if (level!.seesWholeOrg) return true;
    return propertyId != null && assignedPropertyIds.contains(propertyId);
  }

  bool _allowed(String? propertyId, bool Function(AccessLevel l) capability) {
    if (writesBlocked) return false;
    final l = level;
    if (l == null || !canSee(propertyId)) return false;
    return capability(l);
  }

  bool canEditProperty(String? propertyId) =>
      _allowed(propertyId, (l) => l.canEdit);

  bool canAddExpenseOn(String? propertyId) =>
      _allowed(propertyId, (l) => l.canAddExpense);

  bool canCloseTaskOn(String? propertyId) =>
      _allowed(propertyId, (l) => l.canCloseTask);

  bool canCloseStageOn(String? propertyId) =>
      _allowed(propertyId, (l) => l.canCloseStage);

  bool canClosePropertyOn(String? propertyId) =>
      _allowed(propertyId, (l) => l.canCloseProperty);

  bool canReopenOn(String? propertyId) =>
      _allowed(propertyId, (l) => l.canReopen);

  bool canAddNotesOn(String? propertyId) =>
      _allowed(propertyId, (l) => l.canAddNotes);

  bool canViewStatisticsOn(String? propertyId) {
    final l = level;
    if (l == null || !canSee(propertyId)) return false;
    return l.canViewStatistics;
  }

  /// A worker closes only what is assigned to them.
  bool canCloseTask(String? propertyId, String? assigneeId) {
    if (canEditProperty(propertyId)) return true;
    return canCloseTaskOn(propertyId) && assigneeId == user?.id;
  }

  void clear() {
    user = null;
    orgs = const [];
    organization = null;
    assignedPropertyIds = const {};
    writesBlocked = false;
  }
}

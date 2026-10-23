class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.preferredLang = 'ar',
    this.themeMode = 'system',
    this.fcmToken,
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String preferredLang;
  final String themeMode;
  final String? fcmToken;
  final bool isActive;

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: '${map['id']}',
      fullName: '${map['full_name'] ?? map['fullName'] ?? ''}',
      email: '${map['email'] ?? ''}',
      phone: map['phone']?.toString(),
      avatarUrl: map['avatar_url']?.toString() ?? map['avatarUrl']?.toString(),
      preferredLang: '${map['preferred_lang'] ?? map['preferredLang'] ?? 'ar'}',
      themeMode: '${map['theme_mode'] ?? map['themeMode'] ?? 'system'}',
      fcmToken: map['fcm_token']?.toString(),
      isActive: map['is_active'] != false && map['deleted_at'] == null,
    );
  }
}

/// Access levels, mirroring the `public.access_level` enum.
///
/// This is the only thing that grants permission. A member's job title is
/// free text and carries no rights.
enum AccessLevel {
  owner,
  manager,
  supervisor,
  accountant,
  worker,
  client;

  static AccessLevel? parse(String? raw) => switch (raw) {
        'OWNER' => AccessLevel.owner,
        'MANAGER' => AccessLevel.manager,
        'SUPERVISOR' => AccessLevel.supervisor,
        'ACCOUNTANT' => AccessLevel.accountant,
        'WORKER' => AccessLevel.worker,
        'CLIENT' => AccessLevel.client,
        _ => null,
      };

  String get wire => switch (this) {
        AccessLevel.owner => 'OWNER',
        AccessLevel.manager => 'MANAGER',
        AccessLevel.supervisor => 'SUPERVISOR',
        AccessLevel.accountant => 'ACCOUNTANT',
        AccessLevel.worker => 'WORKER',
        AccessLevel.client => 'CLIENT',
      };

  /// Translation key, e.g. `level_owner`.
  String get labelKey => 'level_$name';

  // Keep these in step with `can_do()` in the migration. The database is the
  // authority; these only decide what the UI offers.
  bool get seesWholeOrg => this == owner || this == manager;
  bool get canEdit => this == owner || this == manager || this == supervisor;
  bool get canAddExpense => this != client;
  bool get canCloseTask => canEdit || this == worker;
  bool get canCloseStage => canEdit;
  bool get canCloseProperty => seesWholeOrg;
  bool get canReopen => seesWholeOrg;
  bool get canInvite => canEdit;
  bool get canViewStatistics => this != worker;
  bool get canAddNotes => this != worker;
  bool get isReadOnly => this == client;
}

class OrganizationModel {
  const OrganizationModel({
    required this.id,
    required this.name,
    required this.ownerId,
    this.logoUrl,
    this.level,
    this.jobTitle,
  });

  final String id;
  final String name;
  final String ownerId;
  final String? logoUrl;
  final AccessLevel? level;
  final String? jobTitle;

  bool get isOwner => level == AccessLevel.owner;
  bool get isManager => level == AccessLevel.manager;
  bool get isSupervisor => level == AccessLevel.supervisor;
  bool get isAccountant => level == AccessLevel.accountant;
  bool get isWorker => level == AccessLevel.worker;
  bool get isClient => level == AccessLevel.client;

  factory OrganizationModel.fromMap(Map<String, dynamic> map) {
    return OrganizationModel(
      id: '${map['id']}',
      name: '${map['name'] ?? ''}',
      ownerId: '${map['ownerId'] ?? map['owner_id'] ?? ''}',
      logoUrl: map['logoUrl']?.toString() ?? map['logo_url']?.toString(),
      level: AccessLevel.parse(
        map['level']?.toString() ?? map['my_level']?.toString(),
      ),
      jobTitle: map['jobTitle']?.toString() ?? map['job_title']?.toString(),
    );
  }
}

class PropertyModel {
  const PropertyModel({
    required this.id,
    required this.name,
    required this.type,
    this.address,
    this.areaSqm,
    this.coverImageUrl,
    this.images = const [],
    this.completionPercentage = 0,
    this.stages = const [],
    this.orgId,
    this.startedAt,
    this.closedAt,
    this.closedBy,
  });

  final String id;
  final String name;
  final String type;
  final String? address;
  final num? areaSqm;
  final String? coverImageUrl;
  final List<String> images;
  final num completionPercentage;
  final List<StageModel> stages;
  final String? orgId;
  final DateTime? startedAt;
  final DateTime? closedAt;
  final String? closedBy;

  bool get isClosed => closedAt != null;

  /// Any unfinished stage past its deadline.
  bool get isLate => !isClosed && stages.any((s) => s.isLate);

  /// Derived, so `status_*` translation keys keep working.
  String get status {
    if (isClosed) return 'completed';
    if (isLate) return 'delayed';
    if (startedAt != null) return 'in_progress';
    return 'planning';
  }

  factory PropertyModel.fromMap(Map<String, dynamic> map) {
    final stages = (map['stages'] as List? ?? const [])
        .map((e) => StageModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final done = stages.where((s) => s.isClosed).length;
    final computed = map['completionPercentage'] ??
        (stages.isEmpty ? 0 : (100 * done / stages.length));
    return PropertyModel(
      id: '${map['id']}',
      name: '${map['name'] ?? ''}',
      type: '${map['type'] ?? ''}',
      address: map['address']?.toString(),
      areaSqm: map['area_sqm'] as num? ?? map['areaSqm'] as num?,
      coverImageUrl:
          map['cover_image_url']?.toString() ?? map['coverImageUrl']?.toString(),
      images: List<String>.from(map['images'] as List? ?? const []),
      completionPercentage: computed as num,
      stages: stages,
      orgId: map['org_id']?.toString() ?? map['orgId']?.toString(),
      startedAt: _time(map['started_at'] ?? map['startedAt']),
      closedAt: _time(map['closed_at'] ?? map['closedAt']),
      closedBy: map['closed_by']?.toString() ?? map['closedBy']?.toString(),
    );
  }
}

DateTime? _time(Object? raw) {
  if (raw == null) return null;
  return DateTime.tryParse('$raw');
}

class StageModel {
  const StageModel({
    required this.id,
    required this.propertyId,
    required this.name,
    required this.order,
    this.deadline,
    this.budgetMin,
    this.budgetMax,
    this.assignedToUserId,
    this.actualExpense = 0,
    this.completionPercentage = 0,
    this.startedAt,
    this.closedAt,
    this.closedBy,
    this.propertyClosedAt,
  });

  final String id;
  final String propertyId;
  final String name;
  final int order;
  final DateTime? deadline;
  final num? budgetMin;
  final num? budgetMax;
  final String? assignedToUserId;
  final num actualExpense;
  final num completionPercentage;
  final DateTime? startedAt;
  final DateTime? closedAt;
  final String? closedBy;

  /// Only filled when the stage was fetched with its parent, see
  /// `StageApis.getById`.
  final DateTime? propertyClosedAt;

  bool get isClosed => closedAt != null;

  /// A stage inside a closed property is locked even if it is still open.
  bool get isLocked => isClosed || propertyClosedAt != null;

  bool get isLate =>
      !isClosed && deadline != null && deadline!.isBefore(DateTime.now());

  String get status {
    if (isClosed) return 'completed';
    if (startedAt != null) return 'in_progress';
    return 'not_started';
  }

  String get budgetStatus {
    if (budgetMax == null || budgetMax == 0) return 'unknown';
    final ratio = actualExpense / budgetMax!;
    if (ratio < 0.8) return 'green';
    if (ratio <= 1) return 'yellow';
    return 'red';
  }

  factory StageModel.fromMap(Map<String, dynamic> map) {
    return StageModel(
      id: '${map['id']}',
      propertyId: '${map['property_id'] ?? map['propertyId'] ?? ''}',
      name: '${map['name'] ?? ''}',
      order: (map['order'] as num?)?.toInt() ?? 0,
      deadline: DateTime.tryParse('${map['deadline'] ?? ''}'),
      budgetMin: map['budget_min'] as num? ?? map['budgetMin'] as num?,
      budgetMax: map['budget_max'] as num? ?? map['budgetMax'] as num?,
      assignedToUserId:
          map['assigned_to_user_id']?.toString() ?? map['assignedToUserId']?.toString(),
      actualExpense: map['actualExpense'] as num? ?? 0,
      completionPercentage: map['completionPercentage'] as num? ?? 0,
      startedAt: _time(map['started_at'] ?? map['startedAt']),
      closedAt: _time(map['closed_at'] ?? map['closedAt']),
      closedBy: map['closed_by']?.toString() ?? map['closedBy']?.toString(),
      propertyClosedAt: _time(map['property_closed_at']),
    );
  }
}

class TaskModel {
  const TaskModel({
    required this.id,
    required this.stageId,
    required this.title,
    this.description,
    this.deadline,
    this.assignedToUserId,
    this.clientId,
    this.startedAt,
    this.closedAt,
    this.closedBy,
  });

  final String id;
  final String stageId;
  final String title;
  final String? description;
  final DateTime? deadline;
  final String? assignedToUserId;
  final String? clientId;
  final DateTime? startedAt;
  final DateTime? closedAt;
  final String? closedBy;

  bool get isClosed => closedAt != null;

  bool get isLate =>
      !isClosed && deadline != null && deadline!.isBefore(DateTime.now());

  String get status {
    if (isClosed) return 'done';
    if (startedAt != null) return 'in_progress';
    return 'pending';
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: '${map['id']}',
      stageId: '${map['stage_id'] ?? map['stageId'] ?? ''}',
      title: '${map['title'] ?? ''}',
      description: map['description']?.toString(),
      deadline: DateTime.tryParse('${map['deadline'] ?? ''}'),
      assignedToUserId:
          map['assigned_to_user_id']?.toString() ?? map['assignedToUserId']?.toString(),
      clientId: map['client_id']?.toString() ?? map['clientId']?.toString(),
      startedAt: _time(map['started_at'] ?? map['startedAt']),
      closedAt: _time(map['closed_at'] ?? map['closedAt']),
      closedBy: map['closed_by']?.toString() ?? map['closedBy']?.toString(),
    );
  }

  /// [status] rebuilds both timestamps together, so the three chips in the UI
  /// always land on a state the getter can read back.
  TaskModel copyWith({String? title, String? status}) {
    final now = DateTime.now();
    return TaskModel(
      id: id,
      stageId: stageId,
      title: title ?? this.title,
      description: description,
      deadline: deadline,
      assignedToUserId: assignedToUserId,
      clientId: clientId,
      startedAt: switch (status) {
        null => startedAt,
        'pending' => null,
        _ => startedAt ?? now,
      },
      closedAt: switch (status) {
        null => closedAt,
        'done' => closedAt ?? now,
        _ => null,
      },
      closedBy: closedBy,
    );
  }
}

class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.propertyId,
    required this.title,
    required this.amount,
    required this.currency,
    required this.date,
    this.stageId,
    this.notes,
    this.receiptImageUrl,
    this.clientId,
  });

  final String id;
  final String propertyId;
  final String? stageId;
  final String title;
  final num amount;
  final String currency;
  final DateTime date;
  final String? notes;
  final String? receiptImageUrl;
  final String? clientId;

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: '${map['id']}',
      propertyId: '${map['property_id'] ?? map['propertyId'] ?? ''}',
      stageId: map['stage_id']?.toString() ?? map['stageId']?.toString(),
      title: '${map['title'] ?? ''}',
      amount: map['amount'] as num? ?? 0,
      currency: '${map['currency'] ?? 'EGP'}',
      date: DateTime.tryParse('${map['date'] ?? ''}') ?? DateTime.now(),
      notes: map['notes']?.toString(),
      receiptImageUrl:
          map['receipt_image_url']?.toString() ?? map['receiptImageUrl']?.toString(),
      clientId: map['client_id']?.toString() ?? map['clientId']?.toString(),
    );
  }
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.relatedEntityId,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedEntityId;

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: '${map['id']}',
      title: '${map['title'] ?? ''}',
      body: '${map['body'] ?? ''}',
      type: '${map['type'] ?? ''}',
      isRead: map['is_read'] == true || map['isRead'] == true,
      createdAt: DateTime.tryParse('${map['created_at'] ?? map['createdAt'] ?? ''}') ??
          DateTime.now(),
      relatedEntityId:
          map['related_entity_id']?.toString() ?? map['relatedEntityId']?.toString(),
    );
  }
}

class MemberModel {
  const MemberModel({
    required this.id,
    required this.userId,
    required this.status,
    this.level,
    this.jobTitle,
    this.fullName,
    this.email,
    this.avatarUrl,
  });

  final String id;
  final String userId;
  final String status;
  final AccessLevel? level;

  /// Free text: «مهندس كهرباء», «عامل نظافة». No effect on permissions.
  final String? jobTitle;
  final String? fullName;
  final String? email;
  final String? avatarUrl;

  String get displayName =>
      fullName?.isNotEmpty == true ? fullName! : (email ?? userId);

  factory MemberModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] is Map
        ? Map<String, dynamic>.from(map['profiles'] as Map)
        : <String, dynamic>{};
    return MemberModel(
      id: '${map['id']}',
      userId: '${map['user_id'] ?? map['userId'] ?? ''}',
      status: '${map['status'] ?? ''}',
      level: AccessLevel.parse(map['level']?.toString()),
      jobTitle: map['job_title']?.toString() ?? map['jobTitle']?.toString(),
      fullName: profile['full_name']?.toString() ?? map['fullName']?.toString(),
      email: profile['email']?.toString() ?? map['email']?.toString(),
      avatarUrl:
          profile['avatar_url']?.toString() ?? map['avatarUrl']?.toString(),
    );
  }
}

class FollowUpNoteModel {
  const FollowUpNoteModel({
    required this.id,
    required this.propertyId,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.stageId,
    this.taskId,
    this.expenseId,
    this.authorName,
  });

  final String id;
  final String propertyId;
  final String? stageId;
  final String? taskId;
  final String? expenseId;
  final String authorId;
  final String? authorName;
  final String body;
  final DateTime createdAt;

  factory FollowUpNoteModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] is Map
        ? Map<String, dynamic>.from(map['profiles'] as Map)
        : <String, dynamic>{};
    return FollowUpNoteModel(
      id: '${map['id']}',
      propertyId: '${map['property_id'] ?? map['propertyId'] ?? ''}',
      stageId: map['stage_id']?.toString() ?? map['stageId']?.toString(),
      taskId: map['task_id']?.toString() ?? map['taskId']?.toString(),
      expenseId: map['expense_id']?.toString() ?? map['expenseId']?.toString(),
      authorId: '${map['author_id'] ?? map['authorId'] ?? ''}',
      authorName:
          profile['full_name']?.toString() ?? map['authorName']?.toString(),
      body: '${map['body'] ?? ''}',
      createdAt:
          DateTime.tryParse('${map['created_at'] ?? map['createdAt'] ?? ''}') ??
              DateTime.now(),
    );
  }
}

class ActivityLogModel {
  const ActivityLogModel({
    required this.id,
    required this.propertyId,
    required this.userId,
    required this.action,
    required this.createdAt,
    this.metadata = const {},
    this.authorName,
  });

  final String id;
  final String propertyId;
  final String userId;
  final String action;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final String? authorName;

  factory ActivityLogModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] is Map
        ? Map<String, dynamic>.from(map['profiles'] as Map)
        : <String, dynamic>{};
    return ActivityLogModel(
      id: '${map['id']}',
      propertyId: '${map['property_id'] ?? map['propertyId'] ?? ''}',
      userId: '${map['user_id'] ?? map['userId'] ?? ''}',
      action: '${map['action'] ?? ''}',
      metadata: map['metadata'] is Map
          ? Map<String, dynamic>.from(map['metadata'] as Map)
          : const {},
      createdAt:
          DateTime.tryParse('${map['created_at'] ?? map['createdAt'] ?? ''}') ??
              DateTime.now(),
      authorName:
          profile['full_name']?.toString() ?? map['authorName']?.toString(),
    );
  }
}

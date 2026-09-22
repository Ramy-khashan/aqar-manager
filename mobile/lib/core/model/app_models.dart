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
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String preferredLang;
  final String themeMode;
  final String? fcmToken;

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
    );
  }
}

class OrganizationModel {
  const OrganizationModel({
    required this.id,
    required this.name,
    required this.ownerId,
    this.logoUrl,
    this.myRole,
    this.propertyTypes = const [],
    this.templates = const [],
  });

  final String id;
  final String name;
  final String ownerId;
  final String? logoUrl;
  final String? myRole;
  final List<Map<String, dynamic>> propertyTypes;
  final List<Map<String, dynamic>> templates;

  bool get isOwner => myRole == 'OWNER';
  bool get isPropertyOwner => myRole == 'PROPERTY_OWNER';
  bool get isSupervisor => myRole == 'SUPERVISOR';
  bool get isSpecialist => myRole == 'SPECIALIST';

  factory OrganizationModel.fromMap(Map<String, dynamic> map) {
    return OrganizationModel(
      id: '${map['id']}',
      name: '${map['name'] ?? ''}',
      ownerId: '${map['ownerId'] ?? map['owner_id'] ?? ''}',
      logoUrl: map['logoUrl']?.toString() ?? map['logo_url']?.toString(),
      myRole: map['myRole']?.toString() ?? map['my_role']?.toString(),
      propertyTypes: List<Map<String, dynamic>>.from(
        (map['propertyTypes'] as List? ?? const []).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      ),
      templates: List<Map<String, dynamic>>.from(
        (map['templates'] as List? ?? const []).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      ),
    );
  }
}

class PropertyModel {
  const PropertyModel({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    this.address,
    this.areaSqm,
    this.coverImageUrl,
    this.images = const [],
    this.completionPercentage = 0,
    this.stages = const [],
    this.organizationId,
  });

  final String id;
  final String name;
  final String type;
  final String status;
  final String? address;
  final num? areaSqm;
  final String? coverImageUrl;
  final List<String> images;
  final num completionPercentage;
  final List<StageModel> stages;
  final String? organizationId;

  factory PropertyModel.fromMap(Map<String, dynamic> map) {
    final stages = (map['stages'] as List? ?? const [])
        .map((e) => StageModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final done = stages.where((s) => s.status == 'completed').length;
    final computed = map['completionPercentage'] ??
        (stages.isEmpty ? 0 : (100 * done / stages.length));
    return PropertyModel(
      id: '${map['id']}',
      name: '${map['name'] ?? ''}',
      type: '${map['type'] ?? ''}',
      status: '${map['status'] ?? 'planning'}',
      address: map['address']?.toString(),
      areaSqm: map['area_sqm'] as num? ?? map['areaSqm'] as num?,
      coverImageUrl:
          map['cover_image_url']?.toString() ?? map['coverImageUrl']?.toString(),
      images: List<String>.from(map['images'] as List? ?? const []),
      completionPercentage: computed as num,
      stages: stages,
      organizationId:
          map['organization_id']?.toString() ?? map['organizationId']?.toString(),
    );
  }
}

class StageModel {
  const StageModel({
    required this.id,
    required this.propertyId,
    required this.name,
    required this.order,
    required this.status,
    this.startDate,
    this.deadline,
    this.budgetMin,
    this.budgetMax,
    this.assignedToUserId,
    this.actualExpense = 0,
    this.completionPercentage = 0,
  });

  final String id;
  final String propertyId;
  final String name;
  final int order;
  final String status;
  final DateTime? startDate;
  final DateTime? deadline;
  final num? budgetMin;
  final num? budgetMax;
  final String? assignedToUserId;
  final num actualExpense;
  final num completionPercentage;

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
      status: '${map['status'] ?? 'not_started'}',
      startDate: DateTime.tryParse('${map['start_date'] ?? map['startDate'] ?? ''}'),
      deadline: DateTime.tryParse('${map['deadline'] ?? ''}'),
      budgetMin: map['budget_min'] as num? ?? map['budgetMin'] as num?,
      budgetMax: map['budget_max'] as num? ?? map['budgetMax'] as num?,
      assignedToUserId:
          map['assigned_to_user_id']?.toString() ?? map['assignedToUserId']?.toString(),
      actualExpense: map['actualExpense'] as num? ?? 0,
      completionPercentage: map['completionPercentage'] as num? ?? 0,
    );
  }
}

class TaskModel {
  const TaskModel({
    required this.id,
    required this.stageId,
    required this.title,
    required this.status,
    this.description,
    this.deadline,
    this.assignedToUserId,
    this.clientId,
  });

  final String id;
  final String stageId;
  final String title;
  final String status;
  final String? description;
  final DateTime? deadline;
  final String? assignedToUserId;
  final String? clientId;

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: '${map['id']}',
      stageId: '${map['stage_id'] ?? map['stageId'] ?? ''}',
      title: '${map['title'] ?? ''}',
      status: '${map['status'] ?? 'pending'}',
      description: map['description']?.toString(),
      deadline: DateTime.tryParse('${map['deadline'] ?? ''}'),
      assignedToUserId:
          map['assigned_to_user_id']?.toString() ?? map['assignedToUserId']?.toString(),
      clientId: map['client_id']?.toString() ?? map['clientId']?.toString(),
    );
  }

  TaskModel copyWith({String? status, String? title}) {
    return TaskModel(
      id: id,
      stageId: stageId,
      title: title ?? this.title,
      status: status ?? this.status,
      description: description,
      deadline: deadline,
      assignedToUserId: assignedToUserId,
      clientId: clientId,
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
    required this.role,
    required this.status,
    this.fullName,
    this.email,
    this.specialty,
  });

  final String id;
  final String userId;
  final String role;
  final String status;
  final String? fullName;
  final String? email;
  final String? specialty;

  factory MemberModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] is Map
        ? Map<String, dynamic>.from(map['profiles'] as Map)
        : <String, dynamic>{};
    return MemberModel(
      id: '${map['id']}',
      userId: '${map['user_id'] ?? map['userId'] ?? ''}',
      role: '${map['role'] ?? ''}',
      status: '${map['status'] ?? ''}',
      fullName: profile['full_name']?.toString() ?? map['fullName']?.toString(),
      email: profile['email']?.toString() ?? map['email']?.toString(),
      specialty: map['specialty']?.toString(),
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

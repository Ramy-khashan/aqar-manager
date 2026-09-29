part of 'property_details_bloc.dart';

class PropertyDetailsState extends Equatable {
  const PropertyDetailsState({
    this.status = RequestStatus.init,
    this.noteStatus = RequestStatus.init,
    this.tab = 0,
    this.property,
    this.expenses = const [],
    this.members = const [],
    this.notes = const [],
    this.activity = const [],
    this.noteStageId,
    this.noteExpenseId,
    this.canEdit = false,
    this.canAddNotes = false,
    this.isReadOnly = false,
    this.canCloseStage = false,
    this.canCloseProperty = false,
    this.canReopen = false,
    this.errorMsg,
  });

  final RequestStatus status;
  final RequestStatus noteStatus;
  final int tab;
  final PropertyModel? property;
  final List<ExpenseModel> expenses;
  final List<MemberModel> members;
  final List<FollowUpNoteModel> notes;
  final List<ActivityLogModel> activity;
  final String? noteStageId;
  final String? noteExpenseId;
  final bool canEdit;
  final bool canAddNotes;
  final bool isReadOnly;
  final bool canCloseStage;
  final bool canCloseProperty;
  final bool canReopen;
  final String? errorMsg;

  bool get isLocked => property?.isClosed ?? false;

  num get spent => expenses.fold<num>(0, (sum, e) => sum + e.amount);

  num get plannedMax {
    final stages = property?.stages ?? const <StageModel>[];
    return stages.fold<num>(0, (sum, s) => sum + (s.budgetMax ?? 0));
  }

  num get remaining => plannedMax - spent;

  PropertyDetailsState copyWith({
    RequestStatus? status,
    RequestStatus? noteStatus,
    int? tab,
    PropertyModel? property,
    List<ExpenseModel>? expenses,
    List<MemberModel>? members,
    List<FollowUpNoteModel>? notes,
    List<ActivityLogModel>? activity,
    String? noteStageId,
    String? noteExpenseId,
    bool clearNoteTarget = false,
    bool? canEdit,
    bool? canAddNotes,
    bool? isReadOnly,
    bool? canCloseStage,
    bool? canCloseProperty,
    bool? canReopen,
    String? errorMsg,
  }) {
    return PropertyDetailsState(
      status: status ?? this.status,
      noteStatus: noteStatus ?? this.noteStatus,
      tab: tab ?? this.tab,
      property: property ?? this.property,
      expenses: expenses ?? this.expenses,
      members: members ?? this.members,
      notes: notes ?? this.notes,
      activity: activity ?? this.activity,
      noteStageId: clearNoteTarget ? noteStageId : (noteStageId ?? this.noteStageId),
      noteExpenseId:
          clearNoteTarget ? noteExpenseId : (noteExpenseId ?? this.noteExpenseId),
      canEdit: canEdit ?? this.canEdit,
      canAddNotes: canAddNotes ?? this.canAddNotes,
      isReadOnly: isReadOnly ?? this.isReadOnly,
      canCloseStage: canCloseStage ?? this.canCloseStage,
      canCloseProperty: canCloseProperty ?? this.canCloseProperty,
      canReopen: canReopen ?? this.canReopen,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [
        status,
        noteStatus,
        tab,
        property,
        expenses,
        members,
        notes,
        activity,
        noteStageId,
        noteExpenseId,
        canEdit,
        canAddNotes,
        isReadOnly,
        canCloseStage,
        canCloseProperty,
        canReopen,
        errorMsg,
      ];
}

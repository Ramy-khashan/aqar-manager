part of 'stage_details_bloc.dart';

class StageDetailsState extends Equatable {
  const StageDetailsState({
    this.status = RequestStatus.init,
    this.noteStatus = RequestStatus.init,
    this.tasks = const [],
    this.notes = const [],
    this.draftTitle = '',
    this.canEdit = false,
    this.canAddExpense = false,
    this.canMarkTaskDone = false,
    this.canAddNotes = false,
    this.canCloseStage = false,
    this.canReopen = false,
    this.stage,
    this.errorMsg,
  });

  final RequestStatus status;
  final RequestStatus noteStatus;
  final List<TaskModel> tasks;
  final List<FollowUpNoteModel> notes;
  final String draftTitle;
  final bool canEdit;
  final bool canAddExpense;
  final bool canMarkTaskDone;
  final bool canAddNotes;
  final bool canCloseStage;
  final bool canReopen;
  final StageModel? stage;
  final String? errorMsg;

  double get progress =>
      tasks.isEmpty ? 0 : tasks.where((t) => t.status == 'done').length / tasks.length;

  bool get isLocked => stage?.isLocked ?? false;

  /// The stage itself is closed, so reopening it is possible. A stage locked
  /// only by its parent has to wait for the property to reopen.
  bool get isStageClosed => stage?.isClosed ?? false;

  bool get showFabs => (canEdit || canAddExpense) && !isLocked;

  StageDetailsState copyWith({
    RequestStatus? status,
    RequestStatus? noteStatus,
    List<TaskModel>? tasks,
    List<FollowUpNoteModel>? notes,
    String? draftTitle,
    bool? canEdit,
    bool? canAddExpense,
    bool? canMarkTaskDone,
    bool? canAddNotes,
    bool? canCloseStage,
    bool? canReopen,
    StageModel? stage,
    String? errorMsg,
  }) {
    return StageDetailsState(
      status: status ?? this.status,
      noteStatus: noteStatus ?? this.noteStatus,
      tasks: tasks ?? this.tasks,
      notes: notes ?? this.notes,
      draftTitle: draftTitle ?? this.draftTitle,
      canEdit: canEdit ?? this.canEdit,
      canAddExpense: canAddExpense ?? this.canAddExpense,
      canMarkTaskDone: canMarkTaskDone ?? this.canMarkTaskDone,
      canAddNotes: canAddNotes ?? this.canAddNotes,
      canCloseStage: canCloseStage ?? this.canCloseStage,
      canReopen: canReopen ?? this.canReopen,
      stage: stage ?? this.stage,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [
        status,
        noteStatus,
        tasks,
        notes,
        draftTitle,
        canEdit,
        canAddExpense,
        canMarkTaskDone,
        canAddNotes,
        canCloseStage,
        canReopen,
        stage,
        errorMsg,
      ];
}

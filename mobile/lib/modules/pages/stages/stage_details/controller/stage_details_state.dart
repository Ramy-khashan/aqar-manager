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
  final String? errorMsg;

  double get progress =>
      tasks.isEmpty ? 0 : tasks.where((t) => t.status == 'done').length / tasks.length;

  bool get showFabs => canEdit || canAddExpense;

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
        errorMsg,
      ];
}

part of 'stage_details_bloc.dart';

abstract class StageDetailsEvent extends Equatable {
  const StageDetailsEvent();
  @override
  List<Object?> get props => [];
}

class StageDetailsLoaded extends StageDetailsEvent {
  const StageDetailsLoaded();
}

class StageTaskTitleChanged extends StageDetailsEvent {
  const StageTaskTitleChanged(this.title);
  final String title;
  @override
  List<Object?> get props => [title];
}

class StageTaskCreated extends StageDetailsEvent {
  const StageTaskCreated();
}

class StageTaskStatusChanged extends StageDetailsEvent {
  const StageTaskStatusChanged({required this.taskId, required this.status});
  final String taskId;
  final String status;
  @override
  List<Object?> get props => [taskId, status];
}

class StageCloseToggled extends StageDetailsEvent {
  const StageCloseToggled({required this.close});
  final bool close;
  @override
  List<Object?> get props => [close];
}

class StageNoteSubmitted extends StageDetailsEvent {
  const StageNoteSubmitted(this.body);
  final String body;
  @override
  List<Object?> get props => [body];
}

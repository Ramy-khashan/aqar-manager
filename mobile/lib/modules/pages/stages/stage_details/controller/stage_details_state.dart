part of 'stage_details_bloc.dart';

class StageDetailsState extends Equatable {
  const StageDetailsState({
    this.status = RequestStatus.init,
    this.tasks = const [],
    this.draftTitle = '',
    this.errorMsg,
  });

  final RequestStatus status;
  final List<TaskModel> tasks;
  final String draftTitle;
  final String? errorMsg;

  double get progress =>
      tasks.isEmpty ? 0 : tasks.where((t) => t.status == 'done').length / tasks.length;

  StageDetailsState copyWith({
    RequestStatus? status,
    List<TaskModel>? tasks,
    String? draftTitle,
    String? errorMsg,
  }) {
    return StageDetailsState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      draftTitle: draftTitle ?? this.draftTitle,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, tasks, draftTitle, errorMsg];
}

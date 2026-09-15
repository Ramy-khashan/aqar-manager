part of 'add_stage_bloc.dart';

abstract class AddStageEvent extends Equatable {
  const AddStageEvent();
  @override
  List<Object?> get props => [];
}

class AddStageDateChanged extends AddStageEvent {
  const AddStageDateChanged(this.date);
  final DateTime date;
  @override
  List<Object?> get props => [date];
}

class AddStageSubmitted extends AddStageEvent {
  const AddStageSubmitted();
}

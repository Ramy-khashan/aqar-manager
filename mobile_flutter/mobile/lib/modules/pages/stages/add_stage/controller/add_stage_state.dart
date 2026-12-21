part of 'add_stage_bloc.dart';

class AddStageState extends Equatable {
  const AddStageState({
    this.status = RequestStatus.init,
    this.deadline,
    this.errorMsg,
  });
  final RequestStatus status;
  final DateTime? deadline;
  final String? errorMsg;
  AddStageState copyWith({RequestStatus? status, DateTime? deadline, String? errorMsg}) {
    return AddStageState(
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      errorMsg: errorMsg,
    );
  }
  @override
  List<Object?> get props => [status, deadline, errorMsg];
}

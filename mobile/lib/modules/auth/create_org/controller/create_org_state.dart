part of 'create_org_bloc.dart';

class CreateOrgState extends Equatable {
  const CreateOrgState({this.status = RequestStatus.init, this.errorMsg});
  final RequestStatus status;
  final String? errorMsg;
  CreateOrgState copyWith({RequestStatus? status, String? errorMsg}) {
    return CreateOrgState(status: status ?? this.status, errorMsg: errorMsg);
  }
  @override
  List<Object?> get props => [status, errorMsg];
}

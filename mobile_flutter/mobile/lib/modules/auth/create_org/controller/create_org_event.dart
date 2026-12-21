part of 'create_org_bloc.dart';

abstract class CreateOrgEvent extends Equatable {
  const CreateOrgEvent();
  @override
  List<Object?> get props => [];
}

class CreateOrgSubmitted extends CreateOrgEvent {
  const CreateOrgSubmitted();
}

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';

part 'create_org_event.dart';
part 'create_org_state.dart';

class CreateOrgBloc extends Bloc<CreateOrgEvent, CreateOrgState> {
  CreateOrgBloc() : super(const CreateOrgState()) {
    on<CreateOrgSubmitted>(_onSubmit);
  }

  static CreateOrgBloc get(BuildContext context) => context.read<CreateOrgBloc>();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();

  Future<void> _onSubmit(CreateOrgSubmitted event, Emitter<CreateOrgState> emit) async {
    if (!formKey.currentState!.validate()) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await AuthApis.createOrganization(nameController.text.trim());
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) => emit(state.copyWith(status: RequestStatus.success)),
    );
  }

  @override
  Future<void> close() {
    nameController.dispose();
    return super.close();
  }
}

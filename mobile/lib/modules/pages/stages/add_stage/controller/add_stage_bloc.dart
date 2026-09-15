import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/repository/apis/stage_apis.dart';
import '../../../../../core/utils/constants/app_enums.dart';

part 'add_stage_event.dart';
part 'add_stage_state.dart';

class AddStageBloc extends Bloc<AddStageEvent, AddStageState> {
  AddStageBloc(this.propertyId) : super(const AddStageState()) {
    on<AddStageDateChanged>((e, emit) => emit(state.copyWith(deadline: e.date)));
    on<AddStageSubmitted>(_onSubmit);
  }

  final String propertyId;
  static AddStageBloc get(BuildContext context) => context.read<AddStageBloc>();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final minController = TextEditingController();
  final maxController = TextEditingController();

  Future<void> _onSubmit(AddStageSubmitted event, Emitter<AddStageState> emit) async {
    if (!formKey.currentState!.validate()) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await StageApis.create(
      propertyId: propertyId,
      name: nameController.text.trim(),
      budgetMin: num.tryParse(minController.text),
      budgetMax: num.tryParse(maxController.text),
      deadline: state.deadline,
    );
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) => emit(state.copyWith(status: RequestStatus.success)),
    );
  }

  @override
  Future<void> close() {
    nameController.dispose();
    minController.dispose();
    maxController.dispose();
    return super.close();
  }
}

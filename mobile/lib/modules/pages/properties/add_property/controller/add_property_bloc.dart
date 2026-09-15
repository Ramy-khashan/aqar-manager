import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/repository/apis/property_apis.dart';
import '../../../../../core/utils/constants/app_enums.dart';

part 'add_property_event.dart';
part 'add_property_state.dart';

class AddPropertyBloc extends Bloc<AddPropertyEvent, AddPropertyState> {
  AddPropertyBloc() : super(const AddPropertyState()) {
    on<AddPropertyTypeChanged>((e, emit) => emit(state.copyWith(type: e.type)));
    on<AddPropertyTemplateChanged>((e, emit) => emit(state.copyWith(template: e.template)));
    on<AddPropertySubmitted>(_onSubmit);
  }

  static AddPropertyBloc get(BuildContext context) => context.read<AddPropertyBloc>();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final areaController = TextEditingController();

  Future<void> _onSubmit(AddPropertySubmitted event, Emitter<AddPropertyState> emit) async {
    if (!formKey.currentState!.validate()) {
      emit(state.copyWith(autoValidate: AutovalidateMode.always));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await PropertyApis.create(
      name: nameController.text.trim(),
      type: state.type,
      address: addressController.text.trim(),
      areaSqm: num.tryParse(areaController.text),
      templateKey: state.template,
    );
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) => emit(state.copyWith(status: RequestStatus.success)),
    );
  }

  @override
  Future<void> close() {
    nameController.dispose();
    addressController.dispose();
    areaController.dispose();
    return super.close();
  }
}

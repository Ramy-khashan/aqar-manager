import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/model/app_models.dart';
import '../../../../../core/repository/apis/expense_apis.dart';
import '../../../../../core/repository/apis/property_apis.dart';
import '../../../../../core/repository/apis/team_apis.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../../../../core/utils/functions/session_service.dart';

part 'property_details_event.dart';
part 'property_details_state.dart';
part 'mixins/property_details_expenses_mixin.dart';
part 'mixins/property_details_media_mixin.dart';

class PropertyDetailsBloc extends Bloc<PropertyDetailsEvent, PropertyDetailsState>
    with PropertyDetailsExpensesMixin, PropertyDetailsMediaMixin {
  PropertyDetailsBloc(this.propertyId) : super(const PropertyDetailsState()) {
    on<PropertyDetailsLoaded>(_onLoad);
    on<PropertyDetailsTabChanged>((e, emit) => emit(state.copyWith(tab: e.tab)));
    on<PropertyExpensesLoaded>(loadExpenses);
    on<PropertyMembersLoaded>(_onMembers);
    on<PropertyPhotoPicked>(pickPhoto);
  }

  final String propertyId;
  static PropertyDetailsBloc get(BuildContext context) =>
      context.read<PropertyDetailsBloc>();

  Future<void> _onLoad(
    PropertyDetailsLoaded event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await PropertyApis.getById(propertyId);
    await result.fold(
      (err) async => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (property) async {
        emit(state.copyWith(status: RequestStatus.success, property: property));
        add(const PropertyExpensesLoaded());
        add(const PropertyMembersLoaded());
      },
    );
  }

  Future<void> _onMembers(
    PropertyMembersLoaded event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    final orgId = sl<SessionService>().organization?.id;
    if (orgId == null) return;
    final result = await TeamApis.members(orgId);
    result.fold(
      (_) {},
      (members) => emit(state.copyWith(members: members)),
    );
  }
}

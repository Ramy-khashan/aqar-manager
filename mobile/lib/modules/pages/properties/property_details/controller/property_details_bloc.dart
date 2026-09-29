import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/model/app_models.dart';
import '../../../../../core/repository/apis/close_apis.dart';
import '../../../../../core/repository/apis/expense_apis.dart';
import '../../../../../core/repository/apis/follow_up_apis.dart';
import '../../../../../core/repository/apis/property_apis.dart';
import '../../../../../core/repository/apis/team_apis.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../../../../core/utils/functions/session_service.dart';
import '../../../../common/navbar/controller/navbar_refresh.dart';

part 'property_details_event.dart';
part 'property_details_state.dart';
part 'mixins/property_details_expenses_mixin.dart';
part 'mixins/property_details_media_mixin.dart';
part 'mixins/property_details_follow_up_mixin.dart';

class PropertyDetailsBloc extends Bloc<PropertyDetailsEvent, PropertyDetailsState>
    with
        PropertyDetailsExpensesMixin,
        PropertyDetailsMediaMixin,
        PropertyDetailsFollowUpMixin {
  PropertyDetailsBloc(this.propertyId) : super(const PropertyDetailsState()) {
    on<PropertyDetailsLoaded>(_onLoad);
    on<PropertyDetailsTabChanged>((e, emit) => emit(state.copyWith(tab: e.tab)));
    on<PropertyExpensesLoaded>(loadExpenses);
    on<PropertyMembersLoaded>(_onMembers);
    on<PropertyPhotoPicked>(pickPhoto);
    on<PropertyFollowUpLoaded>(loadFollowUp);
    on<PropertyNoteTargetChanged>(_onNoteTarget);
    on<PropertyFollowUpNoteSubmitted>(addFollowUpNote);
    on<PropertyCloseToggled>(_onCloseToggled);
    NavbarRefresh.propertyDetailsReload = _reload;
  }

  void _reload() {
    if (!isClosed) add(const PropertyDetailsLoaded());
  }

  final String propertyId;
  static PropertyDetailsBloc get(BuildContext context) =>
      context.read<PropertyDetailsBloc>();

  Future<void> _onLoad(
    PropertyDetailsLoaded event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    final session = sl<SessionService>();
    emit(
      state.copyWith(
        status: RequestStatus.loading,
        canEdit: session.canEditProperty(propertyId),
        canAddNotes: session.canAddNotesOn(propertyId),
        isReadOnly: session.isReadOnly,
        canCloseStage: session.canCloseStageOn(propertyId),
        canCloseProperty: session.canClosePropertyOn(propertyId),
        canReopen: session.canReopenOn(propertyId),
      ),
    );
    final result = await PropertyApis.getById(propertyId);
    await result.fold(
      (err) async => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (property) async {
        emit(state.copyWith(status: RequestStatus.success, property: property));
        add(const PropertyExpensesLoaded());
        add(const PropertyMembersLoaded());
        add(const PropertyFollowUpLoaded());
      },
    );
  }

  void _onNoteTarget(
    PropertyNoteTargetChanged event,
    Emitter<PropertyDetailsState> emit,
  ) {
    emit(
      state.copyWith(
        clearNoteTarget: true,
        noteStageId: event.stageId,
        noteExpenseId: event.expenseId,
      ),
    );
  }

  Future<void> _onCloseToggled(
    PropertyCloseToggled event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    final result = event.close
        ? await CloseApis.close(kind: event.kind, id: event.id)
        : await CloseApis.reopen(kind: event.kind, id: event.id);
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (_) => add(const PropertyDetailsLoaded()),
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

  @override
  Future<void> close() {
    if (NavbarRefresh.propertyDetailsReload == _reload) {
      NavbarRefresh.propertyDetailsReload = null;
    }
    return super.close();
  }
}

part of '../property_details_bloc.dart';

mixin PropertyDetailsFollowUpMixin
    on Bloc<PropertyDetailsEvent, PropertyDetailsState> {
  Future<void> loadFollowUp(
    PropertyFollowUpLoaded event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    final id = state.property?.id;
    if (id == null) return;
    final notes = await FollowUpApis.notes(propertyId: id);
    final activity = await FollowUpApis.activity(id);
    emit(
      state.copyWith(
        notes: notes.fold((_) => state.notes, (items) => items),
        activity: activity.fold((_) => state.activity, (items) => items),
      ),
    );
  }

  Future<void> addFollowUpNote(
    PropertyFollowUpNoteSubmitted event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    final property = state.property;
    final body = event.body.trim();
    if (property == null || body.isEmpty) return;
    emit(state.copyWith(noteStatus: RequestStatus.loading));
    final result = await FollowUpApis.addNote(
      propertyId: property.id,
      body: body,
      stageId: state.noteStageId,
      expenseId: state.noteExpenseId,
    );
    result.fold(
      (err) => emit(state.copyWith(noteStatus: RequestStatus.failed, errorMsg: err)),
      (_) {
        emit(state.copyWith(noteStatus: RequestStatus.success));
        add(const PropertyFollowUpLoaded());
      },
    );
  }
}

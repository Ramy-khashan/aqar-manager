import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/model/app_models.dart';
import '../../../../../core/repository/apis/close_apis.dart';
import '../../../../../core/repository/apis/follow_up_apis.dart';
import '../../../../../core/repository/apis/stage_apis.dart';
import '../../../../../core/repository/apis/task_apis.dart';
import '../../../../../core/sync/sync_service.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../../../../core/utils/functions/session_service.dart';

part 'stage_details_event.dart';
part 'stage_details_state.dart';

class StageDetailsBloc extends Bloc<StageDetailsEvent, StageDetailsState> {
  StageDetailsBloc({required this.stageId, required this.propertyId})
      : super(const StageDetailsState()) {
    on<StageDetailsLoaded>(_onLoad);
    on<StageTaskCreated>(_onCreate);
    on<StageTaskStatusChanged>(_onStatus);
    on<StageTaskTitleChanged>((e, emit) => emit(state.copyWith(draftTitle: e.title)));
    on<StageCloseToggled>(_onCloseToggled);
    on<StageNoteSubmitted>(_onNote);
  }

  final String stageId;
  final String propertyId;
  static StageDetailsBloc get(BuildContext context) => context.read<StageDetailsBloc>();

  Future<void> _onLoad(StageDetailsLoaded event, Emitter<StageDetailsState> emit) async {
    final session = sl<SessionService>();
    emit(
      state.copyWith(
        status: RequestStatus.loading,
        canEdit: session.canEditProperty(propertyId),
        canAddExpense: session.canAddExpenseOn(propertyId),
        canMarkTaskDone: session.canCloseTaskOn(propertyId),
        canAddNotes: session.canAddNotesOn(propertyId),
        canCloseStage: session.canCloseStageOn(propertyId),
        canReopen: session.canReopenOn(propertyId),
      ),
    );
    final result = await TaskApis.list(stageId);
    final notes = await FollowUpApis.notes(propertyId: propertyId, stageId: stageId);
    final stage = await StageApis.getById(stageId);
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (items) => emit(
        state.copyWith(
          status: RequestStatus.success,
          tasks: items,
          notes: notes.fold((_) => const [], (n) => n),
          stage: stage.fold((_) => null, (s) => s),
        ),
      ),
    );
  }

  Future<void> _onCloseToggled(
    StageCloseToggled event,
    Emitter<StageDetailsState> emit,
  ) async {
    final result = event.close
        ? await CloseApis.close(kind: CloseApis.stage, id: stageId)
        : await CloseApis.reopen(kind: CloseApis.stage, id: stageId);
    result.fold(
      (err) => emit(state.copyWith(errorMsg: err)),
      (_) => add(const StageDetailsLoaded()),
    );
  }

  Future<void> _onCreate(StageTaskCreated event, Emitter<StageDetailsState> emit) async {
    if (!state.canEdit || state.isLocked) return;
    final title = state.draftTitle.trim();
    if (title.isEmpty) return;
    final clientId = const Uuid().v4();
    await sl<SyncService>().enqueue(
      entityType: 'task',
      operation: 'create',
      clientId: clientId,
      payload: {'stageId': stageId, 'title': title, 'clientId': clientId},
    );
    emit(state.copyWith(draftTitle: ''));
    add(const StageDetailsLoaded());
  }

  Future<void> _onStatus(
    StageTaskStatusChanged event,
    Emitter<StageDetailsState> emit,
  ) async {
    if (!state.canMarkTaskDone || state.isLocked) return;

    // A worker may only touch what is assigned to them.
    final task = state.tasks.where((t) => t.id == event.taskId);
    if (task.isEmpty) return;
    final session = sl<SessionService>();
    if (!session.canCloseTask(propertyId, task.first.assignedToUserId)) return;

    emit(
      state.copyWith(
        tasks: state.tasks
            .map((t) => t.id == event.taskId ? t.copyWith(status: event.status) : t)
            .toList(),
      ),
    );
    final result = await TaskApis.setStatus(event.taskId, event.status);
    result.fold(
      (err) {
        emit(state.copyWith(errorMsg: err));
        add(const StageDetailsLoaded());
      },
      (_) => null,
    );
  }

  Future<void> _onNote(StageNoteSubmitted event, Emitter<StageDetailsState> emit) async {
    if (!state.canAddNotes) return;
    final body = event.body.trim();
    if (body.isEmpty) return;
    emit(state.copyWith(noteStatus: RequestStatus.loading));
    final result = await FollowUpApis.addNote(
      propertyId: propertyId,
      body: body,
      stageId: stageId,
    );
    result.fold(
      (err) => emit(state.copyWith(noteStatus: RequestStatus.failed, errorMsg: err)),
      (_) {
        emit(state.copyWith(noteStatus: RequestStatus.success));
        add(const StageDetailsLoaded());
      },
    );
  }
}

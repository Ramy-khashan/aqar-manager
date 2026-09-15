import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/model/app_models.dart';
import '../../../../../core/repository/apis/task_apis.dart';
import '../../../../../core/sync/sync_service.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/service_locator.dart';

part 'stage_details_event.dart';
part 'stage_details_state.dart';

class StageDetailsBloc extends Bloc<StageDetailsEvent, StageDetailsState> {
  StageDetailsBloc({required this.stageId, required this.propertyId})
      : super(const StageDetailsState()) {
    on<StageDetailsLoaded>(_onLoad);
    on<StageTaskCreated>(_onCreate);
    on<StageTaskStatusCycled>(_onCycle);
    on<StageTaskTitleChanged>((e, emit) => emit(state.copyWith(draftTitle: e.title)));
  }

  final String stageId;
  final String propertyId;
  static StageDetailsBloc get(BuildContext context) => context.read<StageDetailsBloc>();

  Future<void> _onLoad(StageDetailsLoaded event, Emitter<StageDetailsState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await TaskApis.list(stageId);
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (items) => emit(state.copyWith(status: RequestStatus.success, tasks: items)),
    );
  }

  Future<void> _onCreate(StageTaskCreated event, Emitter<StageDetailsState> emit) async {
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

  Future<void> _onCycle(
    StageTaskStatusCycled event,
    Emitter<StageDetailsState> emit,
  ) async {
    final next = event.status == 'pending'
        ? 'in_progress'
        : event.status == 'in_progress'
            ? 'done'
            : 'pending';
    await TaskApis.updateStatus(event.taskId, next);
    add(const StageDetailsLoaded());
  }
}

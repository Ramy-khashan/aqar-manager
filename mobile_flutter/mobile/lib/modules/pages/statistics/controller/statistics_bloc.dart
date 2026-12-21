import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/statistics_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';

part 'statistics_event.dart';
part 'statistics_state.dart';

class StatisticsBloc extends Bloc<StatisticsEvent, StatisticsState> {
  StatisticsBloc() : super(const StatisticsState()) {
    on<StatisticsLoaded>(_onLoad);
  }

  static StatisticsBloc get(BuildContext context) => context.read<StatisticsBloc>();

  Future<void> _onLoad(StatisticsLoaded event, Emitter<StatisticsState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await StatisticsApis.overview();
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (data) => emit(state.copyWith(status: RequestStatus.success, data: data)),
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/model/app_models.dart';
import '../../../../core/repository/apis/property_apis.dart';
import '../../../../core/utils/constants/app_enums.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(const HomeState()) {
    on<HomeLoaded>(_onLoad);
  }

  static HomeBloc get(BuildContext context) => context.read<HomeBloc>();

  Future<void> _onLoad(HomeLoaded event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await PropertyApis.list();
    result.fold(
      (err) => emit(state.copyWith(status: RequestStatus.failed, errorMsg: err)),
      (items) => emit(state.copyWith(status: RequestStatus.success, properties: items)),
    );
  }
}

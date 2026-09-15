import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/constants/storage_keys.dart';
import '../../../../core/utils/functions/preference_utils.dart';
import '../../../../core/utils/functions/service_locator.dart';

part 'language_event.dart';
part 'language_state.dart';

class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  LanguageBloc() : super(const LanguageState()) {
    on<LanguageSelected>(_onSelect);
  }

  static LanguageBloc get(BuildContext context) => context.read<LanguageBloc>();

  Future<void> _onSelect(LanguageSelected event, Emitter<LanguageState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, code: event.code));
    await sl<PreferenceUtils>().setString(StorageKeys.locale, event.code);
    await sl<PreferenceUtils>().setBool(StorageKeys.onboarded, true);
    emit(state.copyWith(status: RequestStatus.success, code: event.code));
  }
}

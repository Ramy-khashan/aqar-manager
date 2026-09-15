import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repository/apis/notification_apis.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/session_service.dart';
import 'navbar_refresh.dart';

part 'navbar_event.dart';
part 'navbar_state.dart';

class NavbarBloc extends Bloc<NavbarEvent, NavbarState> {
  NavbarBloc() : super(NavbarState.initial()) {
    on<NavbarStarted>(_onStart);
    on<NavbarTabChanged>(_onTab);
    on<NavbarConnectivityChanged>(_onConn);
    on<NavbarRefreshRequested>(_onRefresh);
    NavbarRefresh.bind(({bool resetToHome = true}) {
      add(NavbarRefreshRequested(resetToHome: resetToHome));
    });
  }

  StreamSubscription? _sub;

  static NavbarBloc get(BuildContext context) => context.read<NavbarBloc>();

  Future<void> _onStart(NavbarStarted event, Emitter<NavbarState> emit) async {
    _sub ??= Connectivity().onConnectivityChanged.listen((result) {
      add(NavbarConnectivityChanged(result));
    });
    await _emitSession(emit, index: state.index);
  }

  void _onTab(NavbarTabChanged event, Emitter<NavbarState> emit) {
    emit(state.copyWith(index: event.index));
  }

  void _onConn(NavbarConnectivityChanged event, Emitter<NavbarState> emit) {
    final offline = event.result.contains(ConnectivityResult.none) &&
        event.result.length == 1;
    emit(state.copyWith(offline: offline));
  }

  Future<void> _onRefresh(
    NavbarRefreshRequested event,
    Emitter<NavbarState> emit,
  ) async {
    await _emitSession(emit, index: event.resetToHome ? 0 : state.index);
  }

  Future<void> _emitSession(Emitter<NavbarState> emit, {required int index}) async {
    final session = sl<SessionService>();
    var unread = 0;
    try {
      unread = await NotificationApis.unreadCount();
    } catch (_) {}
    emit(
      state.copyWith(
        index: index,
        orgName: session.organization?.name,
        isOwner: session.isOwner,
        canViewStatistics: session.canViewStatistics,
        unread: unread,
      ),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

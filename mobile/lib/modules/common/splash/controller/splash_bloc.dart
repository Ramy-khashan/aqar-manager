import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/repository/apis/notification_apis.dart';
import '../../../../core/sync/sync_service.dart';
import '../../../../core/utils/constants/storage_keys.dart';
import '../../../../core/utils/functions/notification_service.dart';
import '../../../../core/utils/functions/preference_utils.dart';
import '../../../../core/utils/functions/service_locator.dart';

part 'splash_event.dart';
part 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc(TickerProvider vsync) : super(const SplashState()) {
    _controller = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 1400),
    );
    logoOpacity = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    logoScale = Tween<double>(begin: 0.7, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    textOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1, curve: Curves.easeIn),
    );
    textSlide = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
      ),
    );
    on<InitAppEvent>(_onInit);
  }

  late final AnimationController _controller;
  late final Animation<double> logoOpacity;
  late final Animation<double> logoScale;
  late final Animation<double> textOpacity;
  late final Animation<Offset> textSlide;

  static SplashBloc get(BuildContext context) => context.read<SplashBloc>();

  Future<void> _onInit(InitAppEvent event, Emitter<SplashState> emit) async {
    await _controller.forward();
    final onboarded = sl<PreferenceUtils>().getBool(StorageKeys.onboarded);
    final session = sl<SupabaseClient>().auth.currentSession;
    var hasOrg = false;
    if (session != null) {
      await AuthApis.loadProfile();
      final org = await AuthApis.loadOrganization();
      hasOrg = org != null;
      await NotificationApis.checkDeadlines();
      await sl<NotificationService>().subscribe();
      await sl<SyncService>().start();
    }
    emit(
      state.copyWith(
        isDoneSplash: true,
        isOnboarded: onboarded,
        isLoggedIn: session != null,
        hasOrg: hasOrg,
      ),
    );
  }

  @override
  Future<void> close() {
    _controller.dispose();
    return super.close();
  }
}

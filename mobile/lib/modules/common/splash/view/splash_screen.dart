import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../controller/splash_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final SplashBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = SplashBloc(this)..add(const InitAppEvent());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<SplashBloc, SplashState>(
        listener: (context, state) {
          if (!state.isDoneSplash) return;
          if (state.forceUpdate) {
            RouterHandler.navigate(
              context,
              AppRouterKeys.forceUpdate,
              extra: {'message': state.updateMessage, 'link': state.updateLink},
              routerType: RouterType.pushReplacementNamed,
            );
            return;
          }
          if (state.maintenance) {
            RouterHandler.navigate(
              context,
              AppRouterKeys.maintenance,
              extra: {'message': state.maintenanceMessage},
              routerType: RouterType.pushReplacementNamed,
            );
            return;
          }
          if (!state.isOnboarded) {
            RouterHandler.navigate(
              context,
              AppRouterKeys.language,
              routerType: RouterType.pushReplacementNamed,
            );
            return;
          }
          if (!state.isLoggedIn) {
            RouterHandler.navigate(
              context,
              AppRouterKeys.signIn,
              routerType: RouterType.pushReplacementNamed,
            );
            return;
          }
          RouterHandler.navigate(
            context,
            state.hasOrg ? AppRouterKeys.navbar : AppRouterKeys.createOrg,
            routerType: RouterType.pushReplacementNamed,
          );
        },
        child: Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(gradient: AppGradients.splash),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _bloc.logoOpacity,
                    child: ScaleTransition(
                      scale: _bloc.logoScale,
                      child: AppLogo(
                        size: context.byDevice(
                          mobilePortrait: 168,
                          mobileLandscape: 120,
                          tablet: 220,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 18.height),
                  SlideTransition(
                    position: _bloc.textSlide,
                    child: FadeTransition(
                      opacity: _bloc.textOpacity,
                      child: Column(
                        children: [
                          Text(
                            'AQAR MANAGER',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                              fontSize: context.responsiveFontScale(28),
                            ),
                          ),
                          Text(
                            'app_name'.tr(),
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: context.responsiveFontScale(14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

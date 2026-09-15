import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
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
          backgroundColor: AppColors.primary,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _bloc.logoOpacity,
                  child: ScaleTransition(
                    scale: _bloc.logoScale,
                    child: const Icon(
                      Icons.apartment_rounded,
                      size: 92,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SlideTransition(
                  position: _bloc.textSlide,
                  child: FadeTransition(
                    opacity: _bloc.textOpacity,
                    child: Text(
                      'app_name'.tr(),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

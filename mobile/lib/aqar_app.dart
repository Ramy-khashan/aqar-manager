import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'config/app_controller/app_controller_bloc.dart';
import 'config/router/app_router.dart';
import 'config/theme/theme.dart';
import 'core/utils/constants/app_config.dart';
import 'core/utils/functions/notification_service.dart';
import 'core/utils/functions/service_locator.dart';

class AqarApp extends StatefulWidget {
  const AqarApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  State<AqarApp> createState() => _AqarAppState();
}

class _AqarAppState extends State<AqarApp> {
  @override
  void initState() {
    super.initState();
    sl<NotificationService>().onOpened = (data) {
      sl<NotificationService>().openFromPayload(data['payload']?.toString());
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<AppControllerBloc>()..add(const AppControllerInit()),
      child: BlocBuilder<AppControllerBloc, AppControllerState>(
        buildWhen: (p, c) => p.themeMode != c.themeMode,
        builder: (context, appState) {
          return ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            builder: (_, __) {
              return MaterialApp.router(
                title: AppConfig.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: appState.themeMode,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                scaffoldMessengerKey: AqarApp.messengerKey,
                routerConfig: appRouter,
              );
            },
          );
        },
      ),
    );
  }
}

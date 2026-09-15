import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../pages/home/controller/home_bloc.dart';
import '../../../pages/home/view/home_screen.dart';
import '../../../pages/statistics/controller/statistics_bloc.dart';
import '../../../pages/statistics/view/statistics_screen.dart';
import '../../../pages/team/controller/team_bloc.dart';
import '../../../pages/team/view/team_screen.dart';
import '../../notification/controller/notification_bloc.dart';
import '../../notification/view/notification_screen.dart';
import '../../settings/controller/settings_bloc.dart';
import '../../settings/view/settings_screen.dart';
import '../controller/navbar_bloc.dart';

class NavbarScreen extends StatelessWidget {
  const NavbarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => HomeBloc()..add(const HomeLoaded())),
        BlocProvider(create: (_) => TeamBloc()..add(const TeamLoaded())),
        BlocProvider(create: (_) => StatisticsBloc()..add(const StatisticsLoaded())),
        BlocProvider(create: (_) => NotificationBloc()..add(const NotificationLoaded())),
        BlocProvider(create: (_) => SettingsBloc()..add(const SettingsStarted())),
      ],
      child: BlocBuilder<NavbarBloc, NavbarState>(
        builder: (context, state) {
          final tabs = <Widget>[
            const HomeScreen(),
            const TeamScreen(),
            if (state.canViewStatistics) const StatisticsScreen(),
            const NotificationScreen(),
            const SettingsScreen(),
          ];
          final destinations = [
            NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: 'home'.tr()),
            NavigationDestination(icon: const Icon(Icons.groups_outlined), selectedIcon: const Icon(Icons.groups), label: 'team'.tr()),
            if (state.canViewStatistics)
              NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights), label: 'statistics'.tr()),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: state.unread > 0,
                label: Text('${state.unread}'),
                child: const Icon(Icons.notifications_outlined),
              ),
              selectedIcon: const Icon(Icons.notifications),
              label: 'notifications'.tr(),
            ),
            NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: 'settings'.tr()),
          ];
          final index = state.index.clamp(0, tabs.length - 1);
          return Scaffold(
            appBar: AppBar(
              title: Text(state.orgName.isEmpty ? 'app_name'.tr() : state.orgName),
              actions: [
                IconButton(
                  onPressed: () => NavbarBloc.get(context).add(NavbarTabChanged(destinations.length - 2)),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ],
            ),
            floatingActionButton: state.isOwner && index == 0
                ? FloatingActionButton.extended(
                    onPressed: () => RouterHandler.navigate(context, AppRouterKeys.addProperty),
                    icon: const Icon(Icons.add),
                    label: Text('add_property'.tr()),
                  ).animate().scale()
                : null,
            body: Column(
              children: [
                if (state.offline)
                  Container(
                    width: double.infinity,
                    color: AppColors.warning.withValues(alpha: 0.25),
                    padding: const EdgeInsets.all(8),
                    child: Text('offline_banner'.tr(), textAlign: TextAlign.center),
                  ).animate().fadeIn().slideY(begin: -0.4),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: KeyedSubtree(
                      key: ValueKey(index),
                      child: tabs[index],
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              destinations: destinations,
              onDestinationSelected: (i) => NavbarBloc.get(context).add(NavbarTabChanged(i)),
            ),
          );
        },
      ),
    );
  }
}

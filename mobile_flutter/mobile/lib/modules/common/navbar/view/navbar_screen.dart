import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/sync/sync_service.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/service_locator.dart';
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
import 'widget/glass_nav.dart';

class NavbarScreen extends StatelessWidget {
  const NavbarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => HomeBloc()..add(const HomeLoaded())),
        BlocProvider(create: (_) => TeamBloc()..add(const TeamLoaded())),
        BlocProvider(
          create: (_) => StatisticsBloc()..add(const StatisticsLoaded()),
        ),
        BlocProvider(
          create: (_) => NotificationBloc()..add(const NotificationLoaded()),
        ),
        BlocProvider(
          create: (_) => SettingsBloc()..add(const SettingsStarted()),
        ),
      ],
      child: BlocBuilder<NavbarBloc, NavbarState>(
        builder: (context, state) {
          final tabs = <Widget>[
            const HomeScreen(),
            if (state.canViewTeam) const TeamScreen(),
            if (state.canViewStatistics) const StatisticsScreen(),
            const NotificationScreen(),
            const SettingsScreen(),
          ];
          final destinations = <NavTab>[
            (
              icon: PhosphorIconsRegular.house,
              selected: PhosphorIconsFill.house,
              label: 'home'.tr(),
              badge: 0,
            ),
            if (state.canViewTeam)
              (
                icon: PhosphorIconsRegular.usersThree,
                selected: PhosphorIconsFill.usersThree,
                label: 'team'.tr(),
                badge: 0,
              ),
            if (state.canViewStatistics)
              (
                icon: PhosphorIconsRegular.chartLineUp,
                selected: PhosphorIconsFill.chartLineUp,
                label: 'statistics'.tr(),
                badge: 0,
              ),
            (
              icon: PhosphorIconsRegular.bell,
              selected: PhosphorIconsFill.bell,
              label: 'notifications'.tr(),
              badge: state.unread,
            ),
            (
              icon: PhosphorIconsRegular.gear,
              selected: PhosphorIconsFill.gear,
              label: 'settings'.tr(),
              badge: 0,
            ),
          ];
          void select(int i) =>
              NavbarBloc.get(context).add(NavbarTabChanged(i));
          // Tablets and landscape phones get a side rail; phones in portrait a bottom bar.
          final rail = context.isTablet || context.isLandscape;
          final index = state.index.clamp(0, tabs.length - 1);
          final content = Column(
            children: [
              if (state.writesBlocked)
                _banner(
                  context,
                  'maintenance_read_only'.tr(),
                  AppColors.warning,
                )
              else if (state.offline)
                _banner(context, 'offline_banner'.tr(), AppColors.warning),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: KeyedSubtree(key: ValueKey(index), child: tabs[index]),
                ),
              ),
            ],
          );

          return Scaffold(
            appBar: AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(size: 36),
                  SizedBox(width: 10.width),
                  Flexible(
                    child: Text(
                      state.orgName.isEmpty ? 'AQAR MANAGER' : state.orgName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                _SyncBadge(pending: state.pendingSync, offline: state.offline),
                IconButton(
                  onPressed: () => NavbarBloc.get(
                    context,
                  ).add(NavbarTabChanged(destinations.length - 2)),
                  icon: Icon(
                    PhosphorIconsRegular.bell,
                    color: AppColors.accent(context),
                  ),
                ),
              ],
            ),
            floatingActionButton: _fab(context, state, index),
            body: rail
                ? Row(
                    children: [
                      GlassNavRail(
                        tabs: destinations,
                        index: index,
                        onSelect: select,
                        leading: const AppLogo(size: 48),
                      ),
                      Expanded(child: content),
                    ],
                  )
                : content,
            bottomNavigationBar: rail
                ? null
                : GlassTabBar(
                    tabs: destinations,
                    index: index,
                    onSelect: select,
                  ),
          );
        },
      ),
    );
  }

  Widget _banner(BuildContext context, String text, Color color) {
    return Container(
      width: double.infinity,
      color: AppColors.tape,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    ).animate().fadeIn().slideY(begin: -0.4);
  }

  Widget? _fab(BuildContext context, NavbarState state, int index) {
    if (index != 0 || state.writesBlocked) return null;
    if (!state.isOwner && !state.canInvite) return null;
    return FloatingActionButton(
      onPressed: () => _openQuickActions(context, state),
      child: const Icon(PhosphorIconsRegular.plus),
    ).animate().scale();
  }

  void _openQuickActions(BuildContext context, NavbarState state) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.isOwner)
              ListTile(
                leading: Icon(
                  PhosphorIconsRegular.buildings,
                  color: AppColors.accent(ctx),
                ),
                title: Text('add_property'.tr()),
                onTap: () {
                  Navigator.pop(ctx);
                  RouterHandler.navigate(context, AppRouterKeys.addProperty);
                },
              ),
            if (state.canInvite)
              ListTile(
                leading: Icon(
                  PhosphorIconsRegular.userPlus,
                  color: AppColors.accent(ctx),
                ),
                title: Text('invite_member'.tr()),
                onTap: () {
                  Navigator.pop(ctx);
                  RouterHandler.navigate(context, AppRouterKeys.inviteMember);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SyncBadge extends StatelessWidget {
  const _SyncBadge({required this.pending, required this.offline});
  final int pending;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final syncing = sl<SyncService>().isSyncing.value;
    final color = offline || pending > 0
        ? AppColors.tape
        : AppColors.ok(context);
    return IconButton(
      tooltip: offline
          ? 'offline_banner'.tr()
          : pending > 0
          ? '${'pending_sync'.tr()} ($pending)'
          : 'sync_success'.tr(),
      onPressed: () =>
          RouterHandler.navigate(context, AppRouterKeys.syncStatus),
      icon: Badge(
        isLabelVisible: pending > 0,
        label: Text('$pending'),
        child: Icon(
          syncing
              ? PhosphorIconsRegular.arrowsClockwise
              : offline
              ? PhosphorIconsRegular.cloudSlash
              : pending > 0
              ? PhosphorIconsRegular.cloudArrowUp
              : PhosphorIconsRegular.cloudCheck,
          color: color,
        ),
      ),
    );
  }
}

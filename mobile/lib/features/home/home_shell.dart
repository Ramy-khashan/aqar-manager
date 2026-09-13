import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/core/theme/app_theme.dart';
import 'package:aqar_manager/features/auth/session.dart';
import 'package:aqar_manager/features/home/dashboard_tab.dart';
import 'package:aqar_manager/features/team/presentation/team_tab.dart';
import 'package:aqar_manager/features/statistics/presentation/statistics_tab.dart';
import 'package:aqar_manager/features/notifications/presentation/notifications_tab.dart';
import 'package:aqar_manager/features/settings/settings_tab.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    Connectivity().onConnectivityChanged.listen((result) {
      final offline = result.contains(ConnectivityResult.none) && result.length == 1;
      if (mounted) setState(() => _offline = offline);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final org = session.organization;
    final isOwner = session.isOwner;
    final tabs = <Widget>[
      const DashboardTab(),
      const TeamTab(),
      if (isOwner) const StatisticsTab(),
      const NotificationsTab(),
      const SettingsTab(),
    ];
    final destinations = [
      NavigationDestination(icon: const Icon(Icons.home_outlined), label: 'home'.tr()),
      NavigationDestination(icon: const Icon(Icons.groups_outlined), label: 'team'.tr()),
      if (isOwner)
        NavigationDestination(icon: const Icon(Icons.insights_outlined), label: 'statistics'.tr()),
      NavigationDestination(icon: const Icon(Icons.notifications_outlined), label: 'notifications'.tr()),
      NavigationDestination(icon: const Icon(Icons.settings_outlined), label: 'settings'.tr()),
    ];
    final safeIndex = _index.clamp(0, tabs.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(org?['name']?.toString() ?? 'app_name'.tr()),
        actions: [
          IconButton(
            onPressed: () => setState(() => _index = destinations.length - 2),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_offline)
            Container(
              width: double.infinity,
              color: AppColors.warning.withValues(alpha: 0.2),
              padding: const EdgeInsets.all(8),
              child: Text('offline_banner'.tr(), textAlign: TextAlign.center),
            ),
          Expanded(child: tabs[safeIndex]),
        ],
      ),
      floatingActionButton: isOwner && safeIndex == 0
          ? FloatingActionButton(
              onPressed: () => context.push('/properties/new'),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        destinations: destinations,
        onDestinationSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}

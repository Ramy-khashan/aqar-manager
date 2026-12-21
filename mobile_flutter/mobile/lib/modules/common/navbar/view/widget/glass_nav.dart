import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/components/glass.dart';
import '../../../../../core/utils/constants/app_colors.dart';

/// One tab: outline icon, filled icon for the selected state, label, badge count.
typedef NavTab = ({IconData icon, IconData selected, String label, int badge});

Widget _tabIcon(NavTab t, bool selected, Color color, {double size = 24}) {
  final icon = Icon(selected ? t.selected : t.icon, color: color, size: size);
  return t.badge > 0 ? Badge(label: Text('${t.badge}'), child: icon) : icon;
}

/// Phone portrait tab bar.
/// iOS: a floating glass capsule with a lens that slides behind the selected tab.
/// Android: an edge-to-edge frosted Material 3 navigation bar.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.tabs,
    required this.index,
    required this.onSelect,
  });
  final List<NavTab> tabs;
  final int index;
  final ValueChanged<int> onSelect;

  void _select(int i) {
    if (i != index) HapticFeedback.selectionClick();
    onSelect(i);
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accent(context);
    final muted = AppColors.mutedText(context);
    if (!isCupertino(context)) {
      return Glass(
        border: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border(context), width: .6),
            ),
          ),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            selectedIndex: index,
            onDestinationSelected: _select,
            destinations: [
              for (final t in tabs)
                NavigationDestination(
                  icon: _tabIcon(t, false, muted),
                  selectedIcon: _tabIcon(t, true, accent),
                  label: t.label,
                ),
            ],
          ),
        ),
      );
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: Glass(
          borderRadius: BorderRadius.circular(34),
          shadow: true,
          child: SizedBox(
            height: 66,
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth / tabs.length;
                return Stack(
                  children: [
                    AnimatedPositionedDirectional(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutBack,
                      start: index * w + 5,
                      width: w - 10,
                      top: 6,
                      bottom: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent.withValues(
                            alpha: AppColors.isDark(context) ? .18 : .10,
                          ),
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < tabs.length; i++)
                          Expanded(
                            child: Semantics(
                              selected: i == index,
                              button: true,
                              label: tabs[i].label,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _select(i),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _tabIcon(
                                      tabs[i],
                                      i == index,
                                      i == index ? accent : muted,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      tabs[i].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: i == index
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: i == index
                                            ? AppColors.titleText(context)
                                            : muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Side navigation for tablets and landscape phones: a floating glass column on
/// iOS, a frosted edge rail on Android. Labels hide on short screens.
class GlassNavRail extends StatelessWidget {
  const GlassNavRail({
    super.key,
    required this.tabs,
    required this.index,
    required this.onSelect,
    this.leading,
  });
  final List<NavTab> tabs;
  final int index;
  final ValueChanged<int> onSelect;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accent(context);
    final muted = AppColors.mutedText(context);
    final compact = MediaQuery.sizeOf(context).height < 520;
    final rail = LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              backgroundColor: Colors.transparent,
              selectedIndex: index,
              minWidth: compact ? 72 : 88,
              groupAlignment: compact ? 0 : -.7,
              indicatorColor: accent.withValues(alpha: .14),
              labelType: compact
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedLabelTextStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.titleText(context),
              ),
              unselectedLabelTextStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: muted,
              ),
              leading: compact || leading == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      child: leading,
                    ),
              onDestinationSelected: (i) {
                HapticFeedback.selectionClick();
                onSelect(i);
              },
              destinations: [
                for (final t in tabs)
                  NavigationRailDestination(
                    icon: _tabIcon(t, false, muted),
                    selectedIcon: _tabIcon(t, true, accent),
                    label: Text(t.label),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (isCupertino(context)) {
      return SafeArea(
        left: !rtl,
        right: rtl,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 0, 12),
          child: Glass(
            borderRadius: BorderRadius.circular(30),
            shadow: true,
            child: rail,
          ),
        ),
      );
    }
    return Glass(
      border: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: AppColors.border(context), width: .6),
          ),
        ),
        child: SafeArea(left: !rtl, right: rtl, child: rail),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/model/app_models.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/session_service.dart';
import '../controller/home_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.status == RequestStatus.loading ||
            state.status == RequestStatus.init) {
          return const AppLoader();
        }
        if (state.status == RequestStatus.failed) {
          return Center(
            child: TextButton(
              onPressed: () => HomeBloc.get(context).add(const HomeLoaded()),
              child: Text('retry'.tr()),
            ),
          );
        }
        final session = sl<SessionService>();
        final ownerPortal = session.isPropertyOwner;
        return RefreshIndicator(
          onRefresh: () async => HomeBloc.get(context).add(const HomeLoaded()),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: context.responsivePadding,
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ownerPortal ? 'owner_dashboard_title'.tr() : 'welcome_title'.tr(),
                        style: TextStyle(
                          color: AppColors.accent(context),
                          fontWeight: FontWeight.w800,
                          fontSize: context.responsiveFontScale(22),
                        ),
                      ).animate().fadeIn(),
                      Text(
                        ownerPortal
                            ? 'owner_dashboard_subtitle'.tr()
                            : 'welcome_subtitle'.tr(),
                        style: TextStyle(
                          color: AppColors.mutedText(context),
                          fontSize: context.responsiveFontScale(13),
                        ),
                      ),
                      SizedBox(height: 16.height),
                      _KpiGrid(state: state, ownerPortal: ownerPortal),
                      if (state.nextDeadline != null) ...[
                        SizedBox(height: 12.height),
                        _DeadlineCard(item: state.nextDeadline!),
                      ],
                      if (state.delayedStages.isNotEmpty) ...[
                        SizedBox(height: 12.height),
                        _AlertsCard(items: state.delayedStages.take(3).toList()),
                      ],
                      SizedBox(height: 16.height),
                      AppSectionTitle('properties_count'.tr()),
                    ],
                  ),
                ),
              ),
              if (state.properties.isEmpty)
                SliverFillRemaining(
                  child: AppEmpty(
                    message: 'empty_properties'.tr(),
                    actionLabel: session.isOwner ? 'add_property'.tr() : null,
                    onAction: session.isOwner
                        ? () => RouterHandler.navigate(context, AppRouterKeys.addProperty)
                        : null,
                  ),
                )
              else
                SliverPadding(
                  padding: context.responsivePadding,
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: ResponsiveUtils.gridColumns(context),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: context.isTablet ? 2.6 : 2.3,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => FadeSlide(
                        index: i,
                        child: _PropertyCard(property: state.properties[i]),
                      ),
                      childCount: state.properties.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.state, required this.ownerPortal});
  final HomeState state;
  final bool ownerPortal;

  @override
  Widget build(BuildContext context) {
    final tiles = ownerPortal
        ? [
            _chip(context, 'completion'.tr(), '${state.avgCompletion.round()}%'),
            _chip(context, 'spent'.tr(), '${state.spent}'),
            _chip(context, 'planned_budget'.tr(), '${state.plannedMax}'),
            _chip(context, 'overdue'.tr(), '${state.delayedStages.length}'),
          ]
        : [
            _chip(context, 'properties_count'.tr(), '${state.properties.length}'),
            _chip(context, 'completion'.tr(), '${state.avgCompletion.round()}%'),
            _chip(context, 'in_progress'.tr(), '${state.inProgress}'),
            _chip(context, 'overdue'.tr(), '${state.delayedStages.length}'),
          ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: context.byDevice(
        mobilePortrait: 2,
        mobileLandscape: 4,
        tablet: 4,
      ),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: context.isTablet ? 1.6 : 1.45,
      children: tiles,
    ).animate().fadeIn();
  }

  Widget _chip(BuildContext context, String label, String value) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12.radius),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.accent(context),
                fontWeight: FontWeight.w800,
                fontSize: context.responsiveFontScale(20),
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.mutedText(context),
                fontSize: context.responsiveFontScale(12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeadlineCard extends StatelessWidget {
  const _DeadlineCard({required this.item});
  final (PropertyModel, StageModel) item;

  @override
  Widget build(BuildContext context) {
    final date = item.$2.deadline!.toIso8601String().split('T').first;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.event_outlined, color: AppColors.gold),
        title: Text('next_deadline'.tr(), style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${item.$1.name} • ${item.$2.name} • $date'),
        onTap: () => RouterHandler.navigate(
          context,
          AppRouterKeys.propertyDetails,
          pathParameters: {'id': item.$1.id},
        ),
      ),
    );
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.items});
  final List<(PropertyModel, StageModel)> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.error.withValues(alpha: 0.08),
      child: Padding(
        padding: EdgeInsets.all(12.radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'delayed_properties'.tr(),
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.error),
            ),
            ...items.map(
              (e) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${e.$1.name} • ${e.$2.name}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.property});
  final PropertyModel property;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => RouterHandler.navigate(
          context,
          AppRouterKeys.propertyDetails,
          pathParameters: {'id': property.id},
        ),
        child: Padding(
          padding: EdgeInsets.all(14.radius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.apartment_rounded, color: AppColors.gold),
                  SizedBox(width: 8.width),
                  Expanded(
                    child: Text(
                      property.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Chip(
                    label: Text('status_${property.status}'.tr()),
                    backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                    labelStyle: TextStyle(color: AppColors.accent(context), fontSize: 11),
                    side: BorderSide.none,
                  ),
                ],
              ),
              Text(
                'type_${property.type}'.tr(),
                style: TextStyle(color: AppColors.mutedText(context)),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (property.completionPercentage / 100).clamp(0, 1).toDouble(),
                  minHeight: 8,
                  color: AppColors.gold,
                  backgroundColor: AppColors.track(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

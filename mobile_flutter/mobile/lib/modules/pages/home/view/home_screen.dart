import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_surfaces.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/components/building_progress.dart';
import '../../../../core/model/app_models.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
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
        final late_ = state.delayedStages;
        return RefreshIndicator(
          onRefresh: () async => HomeBloc.get(context).add(const HomeLoaded()),
          child: ListView(
            padding: context.responsivePadding.add(
              const EdgeInsets.only(bottom: 32),
            ),
            children: [
              const _Greeting(),
              SizedBox(height: 18.height),
              if (late_.isNotEmpty)
                HazardCard(
                  title: 'delayed_properties'.tr(),
                  subtitle: late_
                      .take(2)
                      .map((e) => '${e.$1.name} — ${e.$2.name}')
                      .join('\n'),
                  actionLabel: 'view_details'.tr(),
                  onAction: () => RouterHandler.navigate(
                    context,
                    AppRouterKeys.propertyDetails,
                    pathParameters: {'id': late_.first.$1.id},
                  ),
                ).animate().fadeIn(),
              if (state.plannedMax > 0) ...[
                SizedBox(height: 12.height),
                _BudgetCard(spent: state.spent, planned: state.plannedMax),
              ],
              SectionHeading('your_properties'.tr()),
              if (state.properties.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 40.height),
                  child: AppEmpty(
                    message: 'empty_properties'.tr(),
                    actionLabel: session.isOwner ? 'add_property'.tr() : null,
                    onAction: session.isOwner
                        ? () => RouterHandler.navigate(
                              context, AppRouterKeys.addProperty)
                        : null,
                  ),
                )
              else
                ...state.properties.asMap().entries.map(
                      (e) => FadeSlide(
                        index: e.key,
                        child: _PropertyRow(property: e.value),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final session = sl<SessionService>();
    final name = (session.user?.fullName ?? '').split(' ').first;
    final morning = DateTime.now().hour < 17;
    final key = morning ? 'greeting_morning' : 'greeting_evening';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          key.tr().replaceFirst('{}', name).trim(),
          style: TextStyle(
            color: AppColors.titleText(context),
            fontWeight: FontWeight.w700,
            fontSize: context.responsiveFontScale(24),
            height: 1.2,
          ),
        ).animate().fadeIn(),
        SizedBox(height: 2.height),
        Text(
          session.isClient
              ? 'owner_dashboard_subtitle'.tr()
              : 'welcome_subtitle'.tr(),
          style: TextStyle(
            color: AppColors.mutedText(context),
            fontSize: context.responsiveFontScale(14),
          ),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.spent, required this.planned});
  final num spent;
  final num planned;

  @override
  Widget build(BuildContext context) {
    final ratio = planned == 0 ? 0.0 : (spent / planned).toDouble();
    final over = ratio > 1;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'budget_sentence'.tr(args: [
                shortMoney(spent),
                shortMoney(planned),
                shortMoney(planned - spent),
              ]),
              style: TextStyle(
                color: AppColors.titleText(context),
                fontWeight: FontWeight.w700,
                fontSize: context.responsiveFontScale(15),
                height: 1.5,
              ),
            ),
            SizedBox(height: 12.height),
            AppProgressBar(
              value: ratio,
              color: over ? AppColors.danger(context) : AppColors.accent(context),
            ),
            SizedBox(height: 6.height),
            Text(
              '${(ratio * 100).round()}% ${'spent_percent'.tr()}',
              style: TextStyle(
                color: AppColors.mutedText(context),
                fontSize: context.responsiveFontScale(12),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }
}

class _PropertyRow extends StatelessWidget {
  const _PropertyRow({required this.property});
  final PropertyModel property;

  @override
  Widget build(BuildContext context) {
    final floors = property.stages
        .map((s) => BuildingFloor(
              label: s.name,
              state: floorStateFor(status: s.status, deadline: s.deadline),
            ))
        .toList();
    final done = property.stages.where((s) => s.status == 'completed').length;
    return Padding(
      padding: EdgeInsets.only(bottom: 10.height),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => RouterHandler.navigate(
            context,
            AppRouterKeys.propertyDetails,
            pathParameters: {'id': property.id},
          ),
          child: Padding(
            padding: EdgeInsets.all(14.radius),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                BuildingProgress(floors: floors, width: 52, height: 68),
                SizedBox(width: 14.width),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        property.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.titleText(context),
                          fontWeight: FontWeight.w700,
                          fontSize: context.responsiveFontScale(16),
                        ),
                      ),
                      Text(
                        property.address?.isNotEmpty == true
                            ? property.address!
                            : 'type_${property.type}'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.mutedText(context),
                          fontSize: context.responsiveFontScale(13),
                        ),
                      ),
                      SizedBox(height: 10.height),
                      AppProgressBar(
                        value: property.completionPercentage / 100,
                      ),
                      SizedBox(height: 6.height),
                      Text(
                        '$done ${'of'.tr()} ${property.stages.length} '
                        '${'stages'.tr()} ${'done_short'.tr()}',
                        style: TextStyle(
                          color: AppColors.mutedText(context),
                          fontSize: context.responsiveFontScale(12),
                        ),
                      ),
                    ],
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

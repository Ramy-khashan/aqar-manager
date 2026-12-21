import 'package:cached_network_image/cached_network_image.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/router/app_router_keys.dart';
import '../../../../../core/components/app_surfaces.dart';
import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/components/building_progress.dart';
import '../../../../../core/components/close_controls.dart';
import '../../../../../core/repository/apis/close_apis.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../../follow_up/view/follow_up_tab.dart';
import '../controller/property_details_bloc.dart';

class PropertyDetailsScreen extends StatelessWidget {
  const PropertyDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PropertyDetailsBloc, PropertyDetailsState>(
      builder: (context, state) {
        if (state.status == RequestStatus.loading || state.property == null) {
          return const Scaffold(body: AppLoader());
        }
        final property = state.property!;
        final followUpFirst = state.isReadOnly;
        return DefaultTabController(
          length: 5,
          initialIndex: followUpFirst ? 0 : 1,
          child: Scaffold(
            appBar: AppBar(
              title: Text(property.name),
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'follow_up'.tr()),
                  Tab(text: 'stages'.tr()),
                  Tab(text: 'expenses'.tr()),
                  Tab(text: 'members'.tr()),
                  Tab(text: 'photos'.tr()),
                ],
              ),
            ),
            floatingActionButton: state.canEdit && !state.isLocked
                ? FloatingActionButton(
                    onPressed: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.addStage,
                      pathParameters: {'id': id},
                    ),
                    child: const Icon(PhosphorIconsRegular.plus),
                  )
                : null,
            body: TabBarView(
              children: [
                const FollowUpTab(),
                _StagesTab(propertyId: id),
                _ExpensesTab(),
                _MembersTab(),
                _PhotosTab(canEdit: state.canEdit && !state.isLocked),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StagesTab extends StatelessWidget {
  const _StagesTab({required this.propertyId});
  final String propertyId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PropertyDetailsBloc>().state;
    final property = state.property;
    final stages = property?.stages ?? [];
    if (stages.isEmpty) return const AppEmpty();

    final floors = stages
        .map((s) => BuildingFloor(
              label: _stageName(s.name),
              state: floorStateFor(status: s.status, deadline: s.deadline),
            ))
        .toList();
    final planned = stages.fold<num>(0, (sum, s) => sum + (s.budgetMax ?? 0));
    final spent = stages.fold<num>(0, (sum, s) => sum + s.actualExpense);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (state.isLocked) ...[
          ClosedBanner(closedAt: property!.closedAt),
          const SizedBox(height: 14),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                BuildingProgress(
                  floors: floors,
                  width: 110,
                  height: 190,
                  showLabels: true,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(property!.completionPercentage).round()}%',
                        style: TextStyle(
                          color: AppColors.titleText(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 34,
                          height: 1,
                        ),
                      ),
                      Text(
                        'completion'.tr(),
                        style: TextStyle(color: AppColors.mutedText(context)),
                      ),
                      if (planned > 0) ...[
                        const SizedBox(height: 16),
                        Text(
                          'budget_sentence'.tr(args: [
                            shortMoney(spent),
                            shortMoney(planned),
                            shortMoney(planned - spent),
                          ]),
                          style: TextStyle(
                            color: AppColors.titleText(context),
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        AppProgressBar(
                          value: spent / planned,
                          color: spent > planned
                              ? AppColors.danger(context)
                              : AppColors.accent(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(),
        SectionHeading('stages'.tr()),
        ...stages.asMap().entries.map((entry) {
          final i = entry.key;
          final s = entry.value;
          final floor = floorStateFor(status: s.status, deadline: s.deadline);
          return FadeSlide(
            index: i,
            child: TimelineEntry(
              title: _stageName(s.name),
              state: floor,
              isLast: i == stages.length - 1,
              tag: _stageTag(floor, s.deadline),
              detail: (s.budgetMax ?? 0) > 0
                  ? 'spent_of'.tr(args: [
                      shortMoney(s.actualExpense),
                      shortMoney(s.budgetMax!),
                    ])
                  : null,
              trailing: Icon(
                PhosphorIconsRegular.caretRight,
                size: 20,
                color: AppColors.mutedText(context),
              ),
              onTap: () => RouterHandler.navigate(
                context,
                AppRouterKeys.stageDetails,
                pathParameters: {'id': s.id},
                queryParameters: {'propertyId': propertyId},
              ),
            ),
          );
        }),
        if (state.isLocked ? state.canReopen : state.canCloseProperty) ...[
          const SizedBox(height: 22),
          CloseToggleButton(
            isClosed: state.isLocked,
            onPressed: () => _toggleProperty(context, state),
          ),
        ],
      ],
    );
  }

  Future<void> _toggleProperty(
    BuildContext context,
    PropertyDetailsState state,
  ) async {
    final property = state.property!;
    final bloc = PropertyDetailsBloc.get(context);
    final ok = await confirmCloseAction(
      context,
      messageKey: state.isLocked ? 'confirm_reopen' : 'confirm_close_property',
      name: property.name,
    );
    if (!ok) return;
    bloc.add(
      PropertyCloseToggled(
        kind: CloseApis.property,
        id: property.id,
        close: !state.isLocked,
      ),
    );
  }

  static String _stageName(String raw) {
    final key = 'stage_$raw';
    final translated = key.tr();
    return translated == key ? raw : translated;
  }

  static String _stageTag(FloorState state, DateTime? deadline) {
    switch (state) {
      case FloorState.done:
        return 'stage_done'.tr();
      case FloorState.late:
        final days = DateTime.now().difference(deadline!).inDays;
        return 'stage_late_by'.tr(args: ['$days']);
      case FloorState.progress:
        if (deadline == null) return 'stage_running'.tr();
        final days = deadline.difference(DateTime.now()).inDays;
        return 'stage_days_left'.tr(args: ['$days']);
      case FloorState.todo:
        return 'stage_not_started'.tr();
    }
  }
}

class _ExpensesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<PropertyDetailsBloc>().state.expenses;
    if (expenses.isEmpty) return const AppEmpty();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      itemCount: expenses.length,
      itemBuilder: (context, i) {
        final e = expenses[i];
        return FadeSlide(
          index: i,
          child: FeedRow(
            author: e.title,
            text: e.title,
            meta: shortDate(context, e.date),
            trailing: Text(
              '${shortMoney(e.amount)} ${e.currency}',
              style: TextStyle(
                color: AppColors.titleText(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MembersTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final members = context.watch<PropertyDetailsBloc>().state.members;
    if (members.isEmpty) return const AppEmpty();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: members.length,
      itemBuilder: (context, i) {
        final m = members[i];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: AppAvatar(name: m.displayName),
          title: Text(
            m.displayName,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.titleText(context),
            ),
          ),
          subtitle: Text(
            [
              if (m.level != null) m.level!.labelKey.tr(),
              if (m.jobTitle?.isNotEmpty == true) m.jobTitle!,
            ].join(' • '),
          ),
        ).animate().fadeIn();
      },
    );
  }
}

class _PhotosTab extends StatelessWidget {
  const _PhotosTab({required this.canEdit});
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final images = context.watch<PropertyDetailsBloc>().state.property?.images ?? [];
    return Column(
      children: [
        if (canEdit)
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton.icon(
              onPressed: () =>
                  PropertyDetailsBloc.get(context).add(const PropertyPhotoPicked()),
              icon: const Icon(PhosphorIconsRegular.cameraPlus),
              label: Text('photos'.tr()),
            ),
          ),
        Expanded(
          child: images.isEmpty
              ? const AppEmpty()
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: images.length,
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(imageUrl: images[i], fit: BoxFit.cover),
                  ).animate().fadeIn(),
                ),
        ),
      ],
    );
  }
}

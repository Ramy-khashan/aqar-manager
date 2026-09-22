import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/router/app_router_keys.dart';
import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/constants/app_enums.dart';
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
            floatingActionButton: state.canEdit
                ? FloatingActionButton(
                    onPressed: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.addStage,
                      pathParameters: {'id': id},
                    ),
                    child: const Icon(Icons.add),
                  )
                : null,
            body: TabBarView(
              children: [
                const FollowUpTab(),
                _StagesTab(propertyId: id),
                _ExpensesTab(),
                _MembersTab(),
                _PhotosTab(canEdit: state.canEdit),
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
    final stages = context.watch<PropertyDetailsBloc>().state.property?.stages ?? [];
    if (stages.isEmpty) return const AppEmpty();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: stages.length,
      itemBuilder: (context, i) {
        final s = stages[i];
        final nameKey = 'stage_${s.name}';
        final title = nameKey.tr();
        return FadeSlide(
          index: i,
          child: Card(
            child: ListTile(
              title: Text(title == nameKey ? s.name : title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (s.completionPercentage / 100).clamp(0, 1).toDouble(),
                    color: AppColors.budgetColor(s.budgetStatus),
                  ),
                  const SizedBox(height: 6),
                  Text('${s.budgetMin ?? 0} - ${s.budgetMax ?? 0}'),
                ],
              ),
              onTap: () => RouterHandler.navigate(
                context,
                AppRouterKeys.stageDetails,
                pathParameters: {'id': s.id},
                queryParameters: {'propertyId': propertyId},
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ExpensesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<PropertyDetailsBloc>().state.expenses;
    if (expenses.isEmpty) return const AppEmpty();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: expenses.length,
      itemBuilder: (context, i) {
        final e = expenses[i];
        return FadeSlide(
          index: i,
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long),
              title: Text(e.title),
              subtitle: Text('${e.amount} ${e.currency}'),
              trailing: Text(e.date.toIso8601String().split('T').first),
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
          leading: const CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text(m.fullName ?? m.email ?? m.userId),
          subtitle: Text('role_${m.role}'.tr()),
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
              icon: const Icon(Icons.add_a_photo_outlined),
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

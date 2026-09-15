import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/model/app_models.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../controller/home_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.status == RequestStatus.loading || state.status == RequestStatus.init) {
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
        return RefreshIndicator(
          onRefresh: () async => HomeBloc.get(context).add(const HomeLoaded()),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _chip(context, 'properties_count'.tr(), '${state.properties.length}'),
                  _chip(context, 'in_progress'.tr(), '${state.inProgress}'),
                  _chip(context, 'completed'.tr(), '${state.completed}'),
                  _chip(context, 'overdue'.tr(), '${state.overdue}'),
                ].animate(interval: 60.ms).fadeIn().slideY(begin: 0.2),
              ),
              const SizedBox(height: 16),
              if (state.properties.isEmpty) const AppEmpty(),
              ...state.properties.asMap().entries.map(
                    (e) => FadeSlide(index: e.key, child: _PropertyCard(property: e.value)),
                  ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(BuildContext context, String label, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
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
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => RouterHandler.navigate(
          context,
          AppRouterKeys.propertyDetails,
          pathParameters: {'id': property.id},
        ),
        title: Text(property.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('type_${property.type}'.tr()),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (property.completionPercentage / 100).clamp(0, 1).toDouble(),
                minHeight: 8,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        trailing: Chip(label: Text('status_${property.status}'.tr())),
      ),
    );
  }
}

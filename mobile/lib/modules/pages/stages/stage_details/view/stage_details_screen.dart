import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/router/app_router_keys.dart';
import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/model/app_models.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../controller/stage_details_bloc.dart';

class StageDetailsScreen extends StatelessWidget {
  const StageDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StageDetailsBloc, StageDetailsState>(
      builder: (context, state) {
        final bloc = StageDetailsBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('stages'.tr())),
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: 'expense',
                onPressed: () => RouterHandler.navigate(
                  context,
                  AppRouterKeys.addExpense,
                  pathParameters: {'id': bloc.stageId},
                  queryParameters: {'propertyId': bloc.propertyId},
                ),
                child: const Icon(Icons.payments_outlined),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: 'task',
                onPressed: () => _openCreate(context),
                child: const Icon(Icons.checklist),
              ),
            ],
          ).animate().scale(),
          body: state.status == RequestStatus.loading
              ? const AppLoader()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: state.progress,
                          minHeight: 10,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          _column(context, 'pending', 'kanban_pending'.tr(), state.tasks),
                          _column(context, 'in_progress', 'kanban_progress'.tr(), state.tasks),
                          _column(context, 'done', 'kanban_done'.tr(), state.tasks),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _column(
    BuildContext context,
    String status,
    String label,
    List<TaskModel> tasks,
  ) {
    final items = tasks.where((t) => t.status == status).toList();
    return Expanded(
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          Expanded(
            child: ListView(
              children: items
                  .map(
                    (t) => Card(
                      child: ListTile(
                        title: Text(t.title),
                        trailing: Icon(
                          status == 'done' ? Icons.check_circle : Icons.circle_outlined,
                          color: status == 'done' ? AppColors.success : null,
                        ),
                        onTap: () => StageDetailsBloc.get(context).add(
                          StageTaskStatusCycled(taskId: t.id, status: t.status),
                        ),
                      ),
                    ).animate().fadeIn(),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _openCreate(BuildContext context) {
    final bloc = StageDetailsBloc.get(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('add_task'.tr(), style: Theme.of(ctx).textTheme.titleLarge),
              TextField(
                onChanged: (v) => bloc.add(StageTaskTitleChanged(v)),
                decoration: InputDecoration(labelText: 'add_task'.tr()),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'save'.tr(),
                onPressed: () {
                  bloc.add(const StageTaskCreated());
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

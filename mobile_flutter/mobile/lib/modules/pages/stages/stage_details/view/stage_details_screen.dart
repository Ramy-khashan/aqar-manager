import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/router/app_router_keys.dart';
import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/components/close_controls.dart';
import '../../../../../core/model/app_models.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../../../properties/follow_up/view/follow_up_tab.dart';
import '../controller/stage_details_bloc.dart';

class StageDetailsScreen extends StatefulWidget {
  const StageDetailsScreen({super.key});

  @override
  State<StageDetailsScreen> createState() => _StageDetailsScreenState();
}

class _StageDetailsScreenState extends State<StageDetailsScreen> {
  final _noteController = TextEditingController();

  static const _columns = <(String, String, IconData)>[
    ('pending', 'kanban_pending', PhosphorIconsRegular.hourglass),
    ('in_progress', 'kanban_progress', PhosphorIconsRegular.playCircle),
    ('done', 'kanban_done', PhosphorIconsRegular.checkCircle),
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StageDetailsBloc, StageDetailsState>(
      listenWhen: (p, c) => p.noteStatus != c.noteStatus,
      listener: (context, state) {
        if (state.noteStatus == RequestStatus.success) {
          _noteController.clear();
          AppToast('note_added'.tr(), state: ToastStates.success);
        }
        if (state.noteStatus == RequestStatus.failed) {
          AppToast(state.errorMsg?.tr() ?? 'error_generic'.tr());
        }
      },
      builder: (context, state) {
        final bloc = StageDetailsBloc.get(context);
        return Scaffold(
          appBar: AppBar(
            title: Text('stages'.tr()),
            actions: [
              if (state.canAddExpense && !state.isLocked)
                IconButton(
                  tooltip: 'add_expense'.tr(),
                  onPressed: () => RouterHandler.navigate(
                    context,
                    AppRouterKeys.addExpense,
                    pathParameters: {'id': bloc.stageId},
                    queryParameters: {'propertyId': bloc.propertyId},
                  ),
                  icon: const Icon(PhosphorIconsRegular.money),
                ),
              if (state.canEdit && !state.isLocked)
                IconButton(
                  tooltip: 'add_task'.tr(),
                  onPressed: () => _openCreate(context),
                  icon: const Icon(PhosphorIconsRegular.listChecks),
                ),
            ],
          ),
          body: state.status == RequestStatus.loading
              ? const AppLoader()
              : ListView(
                  padding: context.responsivePadding.copyWith(bottom: 32),
                  children: [
                    if (state.isLocked) ...[
                      ClosedBanner(closedAt: state.stage?.closedAt),
                      SizedBox(height: 14.height),
                    ],
                    _ProgressHeader(state: state),
                    SizedBox(height: 16.height),
                    if (context.isTablet)
                      SizedBox(
                        height: context.screenHeight * 0.52,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < _columns.length; i++) ...[
                              if (i > 0) SizedBox(width: 12.width),
                              Expanded(
                                child: _TaskColumn(
                                  status: _columns[i].$1,
                                  titleKey: _columns[i].$2,
                                  icon: _columns[i].$3,
                                  state: state,
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      ..._columns.map(
                        (col) => Padding(
                          padding: EdgeInsets.only(bottom: 16.height),
                          child: _TaskColumn(
                            status: col.$1,
                            titleKey: col.$2,
                            icon: col.$3,
                            state: state,
                          ),
                        ),
                      ),
                    AppSectionTitle('notes'.tr()),
                    FollowUpNotesList(notes: state.notes),
                    if (state.canAddNotes && !state.isLocked) ...[
                      SizedBox(height: 12.height),
                      AppTextField(
                        controller: _noteController,
                        label: 'note_hint'.tr(),
                        maxLines: 3,
                      ),
                      SizedBox(height: 12.height),
                      AppButton(
                        label: 'add_note'.tr(),
                        loading: state.noteStatus == RequestStatus.loading,
                        onPressed: () => bloc.add(
                          StageNoteSubmitted(_noteController.text),
                        ),
                      ),
                    ],
                    if (_showCloseToggle(state)) ...[
                      SizedBox(height: 22.height),
                      CloseToggleButton(
                        isClosed: state.isStageClosed,
                        onPressed: () => _toggleStage(context, state),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  /// Hidden while the stage is only locked by a closed property: the property
  /// has to reopen first.
  bool _showCloseToggle(StageDetailsState state) {
    if (state.stage == null) return false;
    if (state.isStageClosed) return state.canReopen;
    return state.canCloseStage && !state.isLocked;
  }

  Future<void> _toggleStage(BuildContext context, StageDetailsState state) async {
    final bloc = StageDetailsBloc.get(context);
    final closed = state.isStageClosed;
    final ok = await confirmCloseAction(
      context,
      messageKey: closed ? 'confirm_reopen' : 'confirm_close_stage',
      name: state.stage!.name,
    );
    if (!ok) return;
    bloc.add(StageCloseToggled(close: !closed));
  }

  void _openCreate(BuildContext context) {
    final bloc = StageDetailsBloc.get(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CreateTaskSheet(bloc: bloc),
    );
  }
}

/// The sheet owns its controller. Disposing it from the caller's
/// `whenComplete` fires while the sheet is still animating out, and the field
/// rebuilds against a dead controller.
class _CreateTaskSheet extends StatefulWidget {
  const _CreateTaskSheet({required this.bloc});
  final StageDetailsBloc bloc;

  @override
  State<_CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<_CreateTaskSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.bloc.state.draftTitle);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    widget.bloc.add(StageTaskTitleChanged(_controller.text));
    widget.bloc.add(const StageTaskCreated());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(controller: _controller, label: 'add_task'.tr()),
          SizedBox(height: 16.height),
          AppButton(label: 'save'.tr(), onPressed: _save),
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.state});
  final StageDetailsState state;

  @override
  Widget build(BuildContext context) {
    final done = state.tasks.where((t) => t.status == 'done').length;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'tasks_progress'.tr(
                namedArgs: {
                  'done': '$done',
                  'total': '${state.tasks.length}',
                },
              ),
              style: TextStyle(
                color: AppColors.accent(context),
                fontWeight: FontWeight.w800,
                fontSize: context.responsiveFontScale(16),
              ),
            ),
            SizedBox(height: 10.height),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: state.progress,
                minHeight: 8,
                color: AppColors.accent(context),
                backgroundColor: AppColors.track(context),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }
}

class _TaskColumn extends StatelessWidget {
  const _TaskColumn({
    required this.status,
    required this.titleKey,
    required this.icon,
    required this.state,
  });

  final String status;
  final String titleKey;
  final IconData icon;
  final StageDetailsState state;

  @override
  Widget build(BuildContext context) {
    final items = state.tasks.where((t) => t.status == status).toList();
    final color = _statusColor(status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.width, vertical: 10.height),
          decoration: BoxDecoration(
            color: color.withValues(alpha: AppColors.isDark(context) ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              SizedBox(width: 8.width),
              Expanded(
                child: Text(
                  titleKey.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.titleText(context),
                    fontWeight: FontWeight.w800,
                    fontSize: context.responsiveFontScale(14),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.height),
        if (items.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.height, horizontal: 8.width),
            child: Text(
              'no_tasks_in_column'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedText(context), fontSize: 13),
            ),
          )
        else
          ...items.asMap().entries.map(
            (e) => Padding(
              padding: EdgeInsets.only(bottom: 10.height),
              child: FadeSlide(
                index: e.key,
                child: _TaskCard(
                  task: e.value,
                  canMove: state.canMarkTaskDone,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.canMove});
  final TaskModel task;
  final bool canMove;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(task.status);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: color),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(12.width, 12.height, 12.width, 12.height),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.titleText(context),
                        fontWeight: FontWeight.w800,
                        fontSize: context.responsiveFontScale(15),
                        height: 1.35,
                      ),
                    ),
                    if (canMove) ...[
                      SizedBox(height: 12.height),
                      _StatusStepper(
                        current: task.status,
                        onChanged: (status) => StageDetailsBloc.get(context).add(
                          StageTaskStatusChanged(taskId: task.id, status: status),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusStepper extends StatelessWidget {
  const _StatusStepper({required this.current, required this.onChanged});
  final String current;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const steps = <(String, String)>[
      ('pending', 'status_pending_short'),
      ('in_progress', 'status_progress_short'),
      ('done', 'status_done_short'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final step in steps)
          _StatusChip(
            label: step.$2.tr(),
            selected: current == step.$1,
            color: _statusColor(step.$1),
            onTap: current == step.$1 ? null : () => onChanged(step.$1),
          ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.color,
    this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? (color == AppColors.tape ? AppColors.ink : Colors.white)
                  : AppColors.titleText(context),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

Color _statusColor(String status) {
  return switch (status) {
    'in_progress' => AppColors.primary,
    'done' => AppColors.success,
    _ => AppColors.muted,
  };
}

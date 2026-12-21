import 'package:cached_network_image/cached_network_image.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/model/app_models.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../property_details/controller/property_details_bloc.dart';

class FollowUpTab extends StatefulWidget {
  const FollowUpTab({super.key});

  @override
  State<FollowUpTab> createState() => _FollowUpTabState();
}

class _FollowUpTabState extends State<FollowUpTab> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PropertyDetailsBloc, PropertyDetailsState>(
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
        final property = state.property;
        if (property == null) return const AppLoader();
        return RefreshIndicator(
          onRefresh: () async {
            PropertyDetailsBloc.get(context).add(const PropertyDetailsLoaded());
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.isReadOnly)
                Card(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(PhosphorIconsRegular.eye, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'follow_up_banner'.tr(),
                            style: TextStyle(color: AppColors.mutedText(context)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _stat('completion'.tr(), '${property.completionPercentage.round()}%'),
                  _stat('spent'.tr(), '${state.spent}'),
                  _stat('planned_budget'.tr(), '${state.plannedMax}'),
                  _stat('remaining_budget'.tr(), '${state.remaining}'),
                  _stat('purchases'.tr(), '${state.expenses.length}'),
                ],
              ),
              const SizedBox(height: 20),
              Text('purchases'.tr(), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              if (state.expenses.isEmpty)
                Text('no_items'.tr(), style: TextStyle(color: AppColors.mutedText(context)))
              else
                ...state.expenses.asMap().entries.map((e) {
                  return FadeSlide(
                    index: e.key,
                    child: _PurchaseTile(
                      expense: e.value,
                      selected: state.noteExpenseId == e.value.id,
                      onNote: state.canAddNotes
                          ? () => PropertyDetailsBloc.get(context).add(
                                PropertyNoteTargetChanged(expenseId: e.value.id),
                              )
                          : null,
                    ),
                  );
                }),
              const SizedBox(height: 20),
              Text('stages'.tr(), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ...property.stages.map((s) {
                final nameKey = 'stage_${s.name}';
                final title = nameKey.tr();
                return Card(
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
                        Text('${'spent'.tr()}: ${s.actualExpense} • ${s.budgetMin ?? 0}-${s.budgetMax ?? 0}'),
                      ],
                    ),
                    trailing: state.canAddNotes
                        ? IconButton(
                            icon: Icon(
                              PhosphorIconsRegular.note,
                              color: state.noteStageId == s.id ? AppColors.primary : null,
                            ),
                            onPressed: () => PropertyDetailsBloc.get(context).add(
                              PropertyNoteTargetChanged(stageId: s.id),
                            ),
                          )
                        : null,
                  ),
                );
              }),
              const SizedBox(height: 20),
              Text('activity'.tr(), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              if (state.activity.isEmpty)
                Text('no_items'.tr(), style: TextStyle(color: AppColors.mutedText(context)))
              else
                ...state.activity.take(12).map((a) {
                  final key = 'activity_${a.action}';
                  final label = key.tr();
                  return ListTile(
                    dense: true,
                    leading: const Icon(PhosphorIconsRegular.path, color: AppColors.primary),
                    title: Text(label == key ? a.action : label),
                    subtitle: Text(a.authorName ?? ''),
                    trailing: Text(
                      a.createdAt.toIso8601String().split('T').first,
                      style: TextStyle(fontSize: 11, color: AppColors.mutedText(context)),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              Text('notes'.tr(), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              FollowUpNotesList(notes: state.notes),
              if (state.canAddNotes) ...[
                const SizedBox(height: 16),
                AppDropdown<String>(
                  title: 'note_target'.tr(),
                  value: _targetValue(state),
                  items: [
                    DropdownMenuItem(
                      value: 'property',
                      child: Text('note_target_property'.tr()),
                    ),
                    ...property.stages.map((s) {
                      final nameKey = 'stage_${s.name}';
                      final title = nameKey.tr();
                      return DropdownMenuItem(
                        value: 'stage:${s.id}',
                        child: Text(title == nameKey ? s.name : title),
                      );
                    }),
                    ...state.expenses.map(
                      (e) => DropdownMenuItem(
                        value: 'expense:${e.id}',
                        child: Text(e.title),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    if (v == null || v == 'property') {
                      PropertyDetailsBloc.get(context).add(
                        const PropertyNoteTargetChanged(),
                      );
                    } else if (v.startsWith('stage:')) {
                      PropertyDetailsBloc.get(context).add(
                        PropertyNoteTargetChanged(stageId: v.substring(6)),
                      );
                    } else if (v.startsWith('expense:')) {
                      PropertyDetailsBloc.get(context).add(
                        PropertyNoteTargetChanged(expenseId: v.substring(8)),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _noteController,
                  label: 'note_hint'.tr(),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'add_note'.tr(),
                  loading: state.noteStatus == RequestStatus.loading,
                  onPressed: () => PropertyDetailsBloc.get(context).add(
                    PropertyFollowUpNoteSubmitted(_noteController.text),
                  ),
                ),
              ],
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  String _targetValue(PropertyDetailsState state) {
    if (state.noteStageId != null) return 'stage:${state.noteStageId}';
    if (state.noteExpenseId != null) return 'expense:${state.noteExpenseId}';
    return 'property';
  }

  Widget _stat(String label, String value) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: AppColors.mutedText(context), fontSize: 12)),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.accent(context),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FollowUpNotesList extends StatelessWidget {
  const FollowUpNotesList({super.key, required this.notes});
  final List<FollowUpNoteModel> notes;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Text('no_items'.tr(), style: TextStyle(color: AppColors.mutedText(context)));
    }
    return Column(
      children: notes
          .map(
            (n) => Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0x33D4AF37),
                  child: Icon(PhosphorIconsRegular.notepad, color: AppColors.primary),
                ),
                title: Text(n.body),
                subtitle: Text(
                  '${n.authorName ?? ''} • ${n.createdAt.toIso8601String().split('T').first}',
                ),
              ),
            ).animate().fadeIn(),
          )
          .toList(),
    );
  }
}

class _PurchaseTile extends StatelessWidget {
  const _PurchaseTile({
    required this.expense,
    required this.selected,
    this.onNote,
  });

  final ExpenseModel expense;
  final bool selected;
  final VoidCallback? onNote;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? AppColors.primary.withValues(alpha: 0.12) : null,
      child: ListTile(
        leading: expense.receiptImageUrl == null
            ? const Icon(PhosphorIconsRegular.receipt)
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: expense.receiptImageUrl!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
        title: Text(expense.title),
        subtitle: Text(
          '${expense.amount} ${expense.currency} • ${expense.date.toIso8601String().split('T').first}'
          '${expense.receiptImageUrl == null ? ' • ${'no_receipt'.tr()}' : ''}',
        ),
        trailing: onNote == null
            ? null
            : IconButton(
                icon: const Icon(PhosphorIconsRegular.note),
                onPressed: onNote,
              ),
        onTap: expense.receiptImageUrl == null
            ? null
            : () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(
                    child: CachedNetworkImage(imageUrl: expense.receiptImageUrl!),
                  ),
                ),
      ),
    );
  }
}

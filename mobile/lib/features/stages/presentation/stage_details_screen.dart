import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/core/theme/app_theme.dart';
import 'package:aqar_manager/features/auth/session.dart';

final stageTasksProvider = FutureProvider.family<List<dynamic>, String>((ref, stageId) async {
  final api = ref.watch(apiClientProvider);
  return List<dynamic>.from(await api.unwrap(await api.dio.get('/stages/$stageId/tasks')) as List);
});

class StageDetailsScreen extends ConsumerWidget {
  const StageDetailsScreen({super.key, required this.stageId, required this.propertyId});
  final String stageId;
  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(stageTasksProvider(stageId));
    return Scaffold(
      appBar: AppBar(title: Text('stages'.tr())),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'expense',
            onPressed: () => context.push('/stages/$stageId/expenses/new?propertyId=$propertyId'),
            child: const Icon(Icons.payments_outlined),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'task',
            onPressed: () async {
              final title = await showDialog<String>(
                context: context,
                builder: (ctx) {
                  final c = TextEditingController();
                  return AlertDialog(
                    title: Text('add_task'.tr()),
                    content: TextField(controller: c),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text('cancel'.tr())),
                      FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text('save'.tr())),
                    ],
                  );
                },
              );
              if (title == null || title.trim().isEmpty) return;
              await ref.read(apiClientProvider).dio.post('/stages/$stageId/tasks', data: {'title': title.trim()});
              ref.invalidate(stageTasksProvider(stageId));
            },
            child: const Icon(Icons.checklist),
          ),
        ],
      ),
      body: tasks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text('error_generic'.tr())),
        data: (items) {
          Widget column(String status, String label) {
            final filtered = items.where((t) => t['status'] == status).toList();
            return Expanded(
              child: Column(
                children: [
                  Text(label),
                  Expanded(
                    child: ListView(
                      children: filtered
                          .map((t) => Card(
                                child: ListTile(
                                  title: Text('${t['title']}'),
                                  trailing: Icon(
                                    status == 'done' ? Icons.check_circle : Icons.circle_outlined,
                                    color: status == 'done' ? AppColors.success : null,
                                  ),
                                  onTap: () async {
                                    final next = status == 'pending'
                                        ? 'in_progress'
                                        : status == 'in_progress'
                                            ? 'done'
                                            : 'pending';
                                    await ref.read(apiClientProvider).dio.patch(
                                      '/tasks/${t['id']}/status',
                                      data: {'status': next},
                                    );
                                    ref.invalidate(stageTasksProvider(stageId));
                                  },
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: LinearProgressIndicator(
                  value: items.isEmpty
                      ? 0
                      : items.where((t) => t['status'] == 'done').length / items.length,
                  color: AppColors.primary,
                ),
              ),
              Expanded(
                child: Row(children: [
                  column('pending', 'kanban_pending'.tr()),
                  column('in_progress', 'kanban_progress'.tr()),
                  column('done', 'kanban_done'.tr()),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}

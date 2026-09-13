import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aqar_manager/core/theme/app_theme.dart';
import 'package:aqar_manager/features/auth/session.dart';

final statsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);
  return Map<String, dynamic>.from(
    await api.unwrap(await api.dio.get('/statistics/overview')) as Map,
  );
});

class StatisticsTab extends ConsumerWidget {
  const StatisticsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(statsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(child: Text('error_permission'.tr())),
      data: (data) {
        final byType = List<Map<String, dynamic>>.from(
          (data['expensesByStageType'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _card(context, 'total_expenses'.tr(), '${data['totalActualExpense'] ?? 0}'),
                _card(
                  context,
                  'planned_budget'.tr(),
                  '${data['totalPlannedBudget']?['min'] ?? 0} - ${data['totalPlannedBudget']?['max'] ?? 0}',
                ),
                _card(context, 'completion'.tr(), '${data['completionPercentage'] ?? 0}%'),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: byType.isEmpty
                      ? [PieChartSectionData(value: 1, color: AppColors.info, title: '')]
                      : byType
                          .asMap()
                          .entries
                          .map(
                            (e) => PieChartSectionData(
                              value: (e.value['total'] as num).toDouble(),
                              title: '${e.value['name']}',
                              color: [AppColors.primary, AppColors.secondary, AppColors.info, AppColors.warning][e.key % 4],
                            ),
                          )
                          .toList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, String label, String value) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

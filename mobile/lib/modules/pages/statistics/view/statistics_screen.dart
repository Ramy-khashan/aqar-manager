import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/statistics_bloc.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatisticsBloc, StatisticsState>(
      builder: (context, state) {
        if (state.status == RequestStatus.loading) return const AppLoader();
        if (state.status == RequestStatus.failed) {
          return Center(child: Text('error_permission'.tr()));
        }
        final data = state.data;
        final byType = List<Map<String, dynamic>>.from(
          (data['expensesByStageType'] as List? ?? []).map(
            (e) => Map<String, dynamic>.from(e as Map),
          ),
        );
        return ListView(
          padding: context.responsivePadding,
          children: [
            Text(
              'statistics'.tr(),
              style: TextStyle(
                color: AppColors.isDark(context) ? AppColors.gold : AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: context.responsiveFontScale(22),
              ),
            ),
            SizedBox(height: 16.height),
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
            ).animate().fadeIn(),
            SizedBox(height: 24.height),
            Card(
              child: SizedBox(
                height: context.byDevice(mobilePortrait: 240, mobileLandscape: 220, tablet: 320),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PieChart(
                    PieChartData(
                      sections: byType.isEmpty
                          ? [PieChartSectionData(value: 1, color: AppColors.info, title: '')]
                          : byType.asMap().entries.map((e) {
                              return PieChartSectionData(
                                value: (e.value['total'] as num).toDouble(),
                                title: '${e.value['name']}',
                                radius: context.isTablet ? 80 : 58,
                                color: [
                                  AppColors.primary,
                                  AppColors.gold,
                                  AppColors.info,
                                  AppColors.warning,
                                ][e.key % 4],
                              );
                            }).toList(),
                    ),
                  ),
                ),
              ),
            ).animate().scale(),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, String label, String value) {
    return SizedBox(
      width: context.byDevice(mobilePortrait: 160, mobileLandscape: 200, tablet: 240),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: AppColors.mutedText(context))),
              Text(
                value,
                style: TextStyle(color: AppColors.accent(context), fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

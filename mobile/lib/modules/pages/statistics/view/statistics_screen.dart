import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_surfaces.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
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
            AppPageTitle('statistics'.tr()),
            SizedBox(height: 16.height),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _card(
                  context,
                  'total_expenses'.tr(),
                  shortMoney((data['totalActualExpense'] as num?) ?? 0),
                ),
                _card(
                  context,
                  'planned_budget'.tr(),
                  shortMoney((data['totalPlannedBudget']?['max'] as num?) ?? 0),
                ),
                _card(context, 'completion'.tr(), '${data['completionPercentage'] ?? 0}%'),
              ],
            ).animate().fadeIn(),
            SectionHeading('budget_vs_spent'.tr()),
            Card(
              child: SizedBox(
                height: context.byDevice(mobilePortrait: 240, mobileLandscape: 220, tablet: 320),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      sections: byType.isEmpty
                          ? [
                              PieChartSectionData(
                                value: 1,
                                color: AppColors.border(context),
                                title: '',
                              )
                            ]
                          : byType.asMap().entries.map((e) {
                              return PieChartSectionData(
                                value: (e.value['total'] as num).toDouble(),
                                title: '${e.value['name']}',
                                radius: context.isTablet ? 80 : 58,
                                titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                                color: [
                                  AppColors.primary,
                                  AppColors.ink,
                                  AppColors.success,
                                  AppColors.tape,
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
              Text(
                label,
                style: TextStyle(
                  color: AppColors.mutedText(context),
                  fontSize: 13,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.titleText(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

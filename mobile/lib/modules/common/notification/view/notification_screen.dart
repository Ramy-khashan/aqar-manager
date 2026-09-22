import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/notification_bloc.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state.status == RequestStatus.loading) return const AppLoader();
        return Column(
          children: [
            Padding(
              padding: context.responsivePadding.copyWith(bottom: 0, top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'notifications'.tr(),
                      style: TextStyle(
                        color: AppColors.isDark(context) ? AppColors.gold : AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: context.responsiveFontScale(22),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => NotificationBloc.get(context)
                        .add(const NotificationMarkAllRead()),
                    child: Text('mark_all_read'.tr()),
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.items.isEmpty
                  ? const AppEmpty()
                  : RefreshIndicator(
                      onRefresh: () async =>
                          NotificationBloc.get(context).add(const NotificationLoaded()),
                      child: ListView.builder(
                        padding: context.responsivePadding,
                        itemCount: state.items.length,
                        itemBuilder: (context, i) {
                          final n = state.items[i];
                          return FadeSlide(
                            index: i,
                            child: Card(
                              color: n.isRead
                                  ? null
                                  : AppColors.gold.withValues(alpha: 0.12),
                              child: ListTile(
                                leading: Icon(
                                  n.isRead
                                      ? Icons.notifications_none
                                      : Icons.notifications_active,
                                  color: AppColors.gold,
                                ),
                                title: Text(n.title),
                                subtitle: Text(n.body),
                                trailing: Text(
                                  n.createdAt.toIso8601String().split('T').first,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                onTap: n.isRead
                                    ? null
                                    : () => NotificationBloc.get(context)
                                        .add(NotificationOpened(n.id)),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

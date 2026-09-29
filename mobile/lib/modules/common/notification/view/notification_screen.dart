import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_surfaces.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/notification_bloc.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state.status == RequestStatus.loading) return const AppLoader();
        final unread = state.items.where((n) => !n.isRead).length;
        return Column(
          children: [
            Padding(
              padding: context.responsivePadding.copyWith(bottom: 0, top: 8),
              child: AppPageTitle(
                'notifications'.tr(),
                subtitle: unread == 0
                    ? null
                    : 'unread_count'.tr(args: ['$unread']),
                trailing: AppLinkButton(
                  label: 'mark_all_read'.tr(),
                  onPressed: () => NotificationBloc.get(context)
                      .add(const NotificationMarkAllRead()),
                ),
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
                            child: FeedRow(
                              author: n.title,
                              text: n.title,
                              meta: '${n.body} • '
                                  '${shortDate(context, n.createdAt)}',
                              unread: !n.isRead,
                              onTap: n.isRead
                                  ? null
                                  : () => NotificationBloc.get(context)
                                      .add(NotificationOpened(n.id)),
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

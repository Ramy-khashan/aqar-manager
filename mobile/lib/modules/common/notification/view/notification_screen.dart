import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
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
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () =>
                    NotificationBloc.get(context).add(const NotificationMarkAllRead()),
                child: Text('mark_all_read'.tr()),
              ),
            ),
            Expanded(
              child: state.items.isEmpty
                  ? const AppEmpty()
                  : ListView.builder(
                      itemCount: state.items.length,
                      itemBuilder: (context, i) {
                        final n = state.items[i];
                        return ListTile(
                          leading: Icon(
                            n.isRead
                                ? Icons.notifications_none
                                : Icons.notifications_active,
                          ),
                          title: Text(n.title),
                          subtitle: Text(n.body),
                          trailing: Text(
                            n.createdAt.toIso8601String().split('T').first,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ).animate().fadeIn(delay: (40 * i).ms);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

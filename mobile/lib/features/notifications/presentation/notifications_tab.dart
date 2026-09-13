import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aqar_manager/features/auth/session.dart';

final notificationsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);
  return Map<String, dynamic>.from(await api.unwrap(await api.dio.get('/notifications')) as Map);
});

class NotificationsTab extends ConsumerWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(child: Text('error_generic'.tr())),
      data: (data) {
        final items = List<Map<String, dynamic>>.from(
          (data['items'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
        );
        return Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () async {
                  await ref.read(apiClientProvider).dio.put('/notifications/read-all');
                  ref.invalidate(notificationsProvider);
                },
                child: Text('mark_all_read'.tr()),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(child: Text('no_items'.tr()))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final n = items[i];
                        return ListTile(
                          leading: Icon(
                            n['isRead'] == true ? Icons.notifications_none : Icons.notifications_active,
                          ),
                          title: Text('${n['title']}'),
                          subtitle: Text('${n['body']}'),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

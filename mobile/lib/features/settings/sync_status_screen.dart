import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aqar_manager/features/auth/session.dart';

class SyncStatusScreen extends ConsumerWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(localDbProvider).syncQueue.values.toList();
    final pending = queue.where((e) => e['status'] == 'pending').length;
    final failed = queue.where((e) => e['status'] == 'failed').length;
    return Scaffold(
      appBar: AppBar(title: Text('sync_status'.tr())),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('${'pending_sync'.tr()}: $pending'),
          Text('Failed: $failed'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ref.read(syncServiceProvider).flush(),
            child: Text('retry_all'.tr()),
          ),
        ],
      ),
    );
  }
}

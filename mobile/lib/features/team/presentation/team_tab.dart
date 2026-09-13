import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/features/auth/session.dart';

final membersProvider = FutureProvider<List<dynamic>>((ref) async {
  final session = ref.watch(sessionProvider);
  final orgId = session.organization?['id'];
  if (orgId == null) return [];
  final api = ref.watch(apiClientProvider);
  return List<dynamic>.from(await api.unwrap(await api.dio.get('/organizations/$orgId/members')) as List);
});

class TeamTab extends ConsumerWidget {
  const TeamTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(membersProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/team/invite'),
        child: const Icon(Icons.person_add_alt),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text('error_generic'.tr())),
        data: (members) => ListView(
          padding: const EdgeInsets.all(16),
          children: members
              .map((m) => Card(
                    child: ListTile(
                      title: Text('${m['user']?['fullName'] ?? ''}'),
                      subtitle: Text('role_${m['role']}'.tr()),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}

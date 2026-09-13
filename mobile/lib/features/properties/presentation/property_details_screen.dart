import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/core/theme/app_theme.dart';
import 'package:aqar_manager/features/auth/session.dart';

final propertyProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  final api = ref.watch(apiClientProvider);
  return Map<String, dynamic>.from(await api.unwrap(await api.dio.get('/properties/$id')) as Map);
});

class PropertyDetailsScreen extends ConsumerWidget {
  const PropertyDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(propertyProvider(id));
    return async.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(appBar: AppBar(), body: Center(child: Text('error_generic'.tr()))),
      data: (property) {
        final stages = List<Map<String, dynamic>>.from(
          (property['stages'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
        );
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text('${property['name']}'),
              bottom: TabBar(tabs: [
                Tab(text: 'stages'.tr()),
                Tab(text: 'expenses'.tr()),
                Tab(text: 'members'.tr()),
                Tab(text: 'photos'.tr()),
              ]),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => context.push('/properties/$id/stages/new'),
              child: const Icon(Icons.add),
            ),
            body: TabBarView(children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: stages
                    .map((s) => Card(
                          child: ListTile(
                            title: Text('stage_${s['name']}'.tr()),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LinearProgressIndicator(
                                  value: ((s['completionPercentage'] ?? 0) as num) / 100,
                                  color: AppColors.budgetColor('${s['budgetStatus']}'),
                                ),
                                Text('${s['budgetMin'] ?? 0} - ${s['budgetMax'] ?? 0}'),
                              ],
                            ),
                            onTap: () => context.push('/stages/${s['id']}?propertyId=$id'),
                          ),
                        ))
                    .toList(),
              ),
              const Center(child: Icon(Icons.receipt_long)),
              const Center(child: Icon(Icons.groups)),
              const Center(child: Icon(Icons.photo_library_outlined)),
            ]),
          ),
        );
      },
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/core/theme/app_theme.dart';
import 'package:aqar_manager/features/auth/session.dart';

final propertiesProvider = FutureProvider<List<dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final data = await api.unwrap(await api.dio.get('/properties')) as Map;
  return List<dynamic>.from(data['items'] as List? ?? const []);
});

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(propertiesProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(child: Text('error_generic'.tr())),
      data: (items) {
        final inProgress = items.where((p) => p['status'] == 'in_progress').length;
        final completed = items.where((p) => p['status'] == 'completed').length;
        final delayed = items.where((p) => (p['completionPercentage'] ?? 0) < 100 && p['status'] == 'delayed').length;
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(propertiesProvider),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _StatChip(label: 'properties_count'.tr(), value: '${items.length}'),
                  _StatChip(label: 'in_progress'.tr(), value: '$inProgress'),
                  _StatChip(label: 'completed'.tr(), value: '$completed'),
                  _StatChip(label: 'overdue'.tr(), value: '$delayed'),
                ],
              ),
              const SizedBox(height: 16),
              if (items.isEmpty) Center(child: Text('no_items'.tr())),
              ...items.map((p) => _PropertyCard(property: Map<String, dynamic>.from(p as Map))),
            ],
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.property});
  final Map<String, dynamic> property;

  @override
  Widget build(BuildContext context) {
    final progress = ((property['completionPercentage'] ?? 0) as num) / 100;
    final typeKey = 'type_${property['type']}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => context.push('/properties/${property['id']}'),
        title: Text('${property['name']}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(typeKey.tr()),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, color: AppColors.primary),
          ],
        ),
        trailing: Chip(label: Text('status_${property['status']}'.tr())),
      ),
    );
  }
}

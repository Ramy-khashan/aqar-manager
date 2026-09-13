import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/features/auth/session.dart';
import 'package:aqar_manager/features/properties/presentation/property_details_screen.dart';

class AddStageScreen extends ConsumerStatefulWidget {
  const AddStageScreen({super.key, required this.propertyId});
  final String propertyId;

  @override
  ConsumerState<AddStageScreen> createState() => _AddStageScreenState();
}

class _AddStageScreenState extends ConsumerState<AddStageScreen> {
  final _name = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  DateTime? _deadline;

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final api = ref.read(apiClientProvider);
    await api.dio.post('/properties/${widget.propertyId}/stages', data: {
      'name': _name.text.trim(),
      'budgetMin': double.tryParse(_min.text),
      'budgetMax': double.tryParse(_max.text),
      'deadline': _deadline?.toIso8601String(),
    });
    ref.invalidate(propertyProvider(widget.propertyId));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('add_stage'.tr())),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: 'stages'.tr())),
          const SizedBox(height: 12),
          TextField(
            controller: _min,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'budget_min'.tr()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _max,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'budget_max'.tr()),
          ),
          const SizedBox(height: 12),
          ListTile(
            title: Text('deadline'.tr()),
            subtitle: Text(_deadline?.toIso8601String().split('T').first ?? '-'),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 3650)),
                initialDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (picked != null) setState(() => _deadline = picked);
            },
          ),
          FilledButton(onPressed: _save, child: Text('save'.tr())),
        ],
      ),
    );
  }
}

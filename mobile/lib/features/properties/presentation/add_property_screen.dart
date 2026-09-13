import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/features/auth/session.dart';
import 'package:aqar_manager/features/home/dashboard_tab.dart';

class AddPropertyScreen extends ConsumerStatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  ConsumerState<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends ConsumerState<AddPropertyScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  String _type = 'apartment';
  String? _template = 'residential_apartment';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final api = ref.read(apiClientProvider);
    await api.dio.post('/properties', data: {
      'name': _name.text.trim(),
      'type': _type,
      'address': _address.text.trim(),
      'templateKey': _template,
    });
    ref.invalidate(propertiesProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    const types = ['apartment', 'house', 'building', 'farm', 'shop', 'land', 'villa'];
    return Scaffold(
      appBar: AppBar(title: Text('add_property'.tr())),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: 'property_name'.tr())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _type,
            items: types
                .map((t) => DropdownMenuItem(value: t, child: Text('type_$t'.tr())))
                .toList(),
            onChanged: (v) => setState(() => _type = v ?? _type),
            decoration: InputDecoration(labelText: 'property_type'.tr()),
          ),
          const SizedBox(height: 12),
          TextField(controller: _address, decoration: InputDecoration(labelText: 'address'.tr())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _template,
            items: const ['residential_apartment', 'villa', 'shop']
                .map((t) => DropdownMenuItem(value: t, child: Text('template_$t'.tr())))
                .toList(),
            onChanged: (v) => setState(() => _template = v),
            decoration: InputDecoration(labelText: 'use_template'.tr()),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _busy ? null : _save, child: Text('save'.tr())),
        ],
      ),
    );
  }
}

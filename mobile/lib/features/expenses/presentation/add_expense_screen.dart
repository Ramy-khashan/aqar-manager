import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:aqar_manager/features/auth/session.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key, required this.stageId, required this.propertyId});
  final String stageId;
  final String propertyId;

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();
  String? _receiptPath;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text) ?? 0;
    if (amount <= 0 || _title.text.trim().isEmpty) return;
    final clientId = const Uuid().v4();
    final payload = {
      'title': _title.text.trim(),
      'amount': amount,
      'currency': 'EGP',
      'date': _date.toIso8601String(),
      'notes': _notes.text.trim(),
      'stageId': widget.stageId,
      'propertyId': widget.propertyId,
      'clientId': clientId,
      'receiptLocalPath': _receiptPath,
    };
    await ref.read(localDbProvider).expenses.put(clientId, {...payload, 'pendingSync': true});
    await ref.read(syncServiceProvider).enqueue(
          entityType: 'expense',
          operation: 'create',
          payload: payload,
          clientId: clientId,
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('add_expense'.tr())),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(controller: _title, decoration: InputDecoration(labelText: 'property_name'.tr())),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'amount'.tr()),
          ),
          const SizedBox(height: 12),
          TextField(controller: _notes, decoration: InputDecoration(labelText: 'notes'.tr())),
          ListTile(
            title: Text('date'.tr()),
            subtitle: Text(_date.toIso8601String().split('T').first),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                initialDate: _date,
              );
              if (picked != null) setState(() => _date = picked);
            },
          ),
          OutlinedButton.icon(
            onPressed: () async {
              final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
              if (file != null) setState(() => _receiptPath = file.path);
            },
            icon: const Icon(Icons.photo),
            label: Text(_receiptPath == null ? 'receipt'.tr() : 'receipt'.tr()),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text('save'.tr())),
        ],
      ),
    );
  }
}

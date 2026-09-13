import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/features/auth/session.dart';
import 'package:aqar_manager/features/team/presentation/team_tab.dart';

class InviteMemberScreen extends ConsumerStatefulWidget {
  const InviteMemberScreen({super.key});

  @override
  ConsumerState<InviteMemberScreen> createState() => _InviteMemberScreenState();
}

class _InviteMemberScreenState extends ConsumerState<InviteMemberScreen> {
  final _email = TextEditingController();
  String _role = 'SPECIALIST';
  final _specialty = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _specialty.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final orgId = ref.read(sessionProvider).organization?['id'];
    await ref.read(apiClientProvider).dio.post('/organizations/$orgId/invitations', data: {
      'invitedEmail': _email.text.trim(),
      'role': _role,
      'specialty': _specialty.text.trim(),
    });
    ref.invalidate(membersProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('invite_member'.tr())),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(controller: _email, decoration: InputDecoration(labelText: 'email'.tr())),
          const SizedBox(height: 12),
          DropdownButtonFormField(
            initialValue: _role,
            items: ['SUPERVISOR', 'SPECIALIST']
                .map((r) => DropdownMenuItem(value: r, child: Text('role_$r'.tr())))
                .toList(),
            onChanged: (v) => setState(() => _role = v ?? _role),
            decoration: InputDecoration(labelText: 'role'.tr()),
          ),
          const SizedBox(height: 12),
          TextField(controller: _specialty, decoration: InputDecoration(labelText: 'specialty'.tr())),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: Text('save'.tr())),
        ],
      ),
    );
  }
}

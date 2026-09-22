import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/remote_config_service.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../../../../core/utils/functions/session_service.dart';
import '../../../../../core/utils/functions/validate.dart';
import '../controller/invite_member_bloc.dart';

class InviteMemberScreen extends StatelessWidget {
  const InviteMemberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InviteMemberBloc, InviteMemberState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == RequestStatus.failed) AppToast(state.errorMsg?.tr());
        if (state.status == RequestStatus.success) {
          AppToast('invite_sent'.tr(), state: ToastStates.success);
          final token = state.inviteToken;
          if (token != null && token.isNotEmpty) {
            _shareInvite(context, token, state.role);
          } else {
            RouterHandler.pop(context);
          }
        }
      },
      builder: (context, state) {
        final bloc = InviteMemberBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('invite_member'.tr())),
          body: Form(
            key: bloc.formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(
                  controller: bloc.emailController,
                  label: 'email'.tr(),
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppDropdown<String>(
                  title: 'role'.tr(),
                  value: state.role,
                  items: ['SUPERVISOR', 'SPECIALIST', 'PROPERTY_OWNER']
                      .where(sl<SessionService>().canInviteRole)
                      .map((r) => DropdownMenuItem(value: r, child: Text('role_$r'.tr())))
                      .toList(),
                  onChanged: (v) => bloc.add(InviteRoleChanged(v ?? state.role)),
                ),
                if (state.role == 'PROPERTY_OWNER') ...[
                  const SizedBox(height: 8),
                  Text(
                    'role_PROPERTY_OWNER_hint'.tr(),
                    style: TextStyle(color: AppColors.mutedText(context), fontSize: 13),
                  ),
                ],
                const SizedBox(height: 16),
                AppFieldTitle('invite_scope'.tr()),
                _ScopeCard(
                  selected: state.scopeAll,
                  title: 'invite_scope_all'.tr(),
                  subtitle: 'invite_scope_all_hint'.tr(),
                  onTap: () => bloc.add(const InviteScopeChanged(allProperties: true)),
                ),
                const SizedBox(height: 8),
                _ScopeCard(
                  selected: !state.scopeAll,
                  title: 'invite_scope_one'.tr(),
                  subtitle: 'invite_scope_one_hint'.tr(),
                  onTap: () => bloc.add(const InviteScopeChanged(allProperties: false)),
                ),
                if (!state.scopeAll) ...[
                  const SizedBox(height: 8),
                  AppDropdown<String>(
                    title: 'invite_pick_property'.tr(),
                    value: state.propertyId,
                    items: state.properties
                        .map(
                          (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                        )
                        .toList(),
                    onChanged: (v) => bloc.add(InvitePropertyChanged(v)),
                    validator: (v) =>
                        state.scopeAll || (v != null && v.toString().isNotEmpty)
                            ? null
                            : 'validation_required'.tr(),
                  ),
                ],
                const SizedBox(height: 12),
                if (state.role != 'PROPERTY_OWNER')
                  AppTextField(
                    controller: bloc.specialtyController,
                    label: 'specialty'.tr(),
                  ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const InviteSubmitted()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _shareInvite(BuildContext context, String token, String role) async {
    final org = sl<SessionService>().organization?.name ?? 'Aqar Manager';
    final text = 'invite_share_text'.tr(
      namedArgs: {
        'org': org,
        'role': 'role_$role'.tr(),
        'token': token,
      },
    );
    final shareWhatsapp = sl<RemoteConfigService>().settings.flag(
      'enable_whatsapp_share',
      fallback: true,
    );
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('invite_share_title'.tr()),
        content: SelectableText(text),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              Navigator.pop(ctx);
              RouterHandler.pop(context);
            },
            child: Text('copy'.tr()),
          ),
          if (shareWhatsapp)
            TextButton(
              onPressed: () async {
                final uri = Uri.parse(
                  'https://wa.me/?text=${Uri.encodeComponent(text)}',
                );
                await launchUrl(uri, mode: LaunchMode.externalApplication);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) RouterHandler.pop(context);
              },
              child: Text('share_whatsapp'.tr()),
            ),
        ],
      ),
    );
  }
}

class _ScopeCard extends StatelessWidget {
  const _ScopeCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? AppColors.gold.withValues(alpha: 0.16) : null,
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          selected ? Icons.check_circle : Icons.circle_outlined,
          color: AppColors.gold,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/model/app_models.dart';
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
            _shareInvite(context, token, state.level);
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
                AppDropdown<AccessLevel>(
                  title: 'access_level'.tr(),
                  value: state.level,
                  items: bloc.invitableLevels
                      .map(
                        (l) => DropdownMenuItem(
                          value: l,
                          child: Text(l.labelKey.tr()),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => bloc.add(InviteLevelChanged(v ?? state.level)),
                ),
                const SizedBox(height: 6),
                Text(
                  '${state.level.labelKey}_hint'.tr(),
                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 13),
                ),
                const SizedBox(height: 16),
                // Free text. Add "handover engineer" without touching the schema.
                AppTextField(
                  controller: bloc.jobTitleController,
                  label: 'job_title_hint'.tr(),
                ),
                if (state.needsProperties) ...[
                  const SizedBox(height: 20),
                  AppFieldTitle('invite_pick_property'.tr()),
                  Text(
                    'invite_pick_property_hint'.tr(),
                    style: TextStyle(color: AppColors.mutedText(context), fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  ...state.properties.map(
                    (p) => _PropertyCheck(
                      name: p.name,
                      selected: state.selected.contains(p.id),
                      onTap: () => bloc.add(InvitePropertyToggled(p.id)),
                    ),
                  ),
                  if (state.properties.isEmpty)
                    Text(
                      'empty_properties'.tr(),
                      style: TextStyle(color: AppColors.mutedText(context)),
                    ),
                ] else ...[
                  const SizedBox(height: 16),
                  Text(
                    'invite_scope_all_hint'.tr(),
                    style: TextStyle(color: AppColors.mutedText(context), fontSize: 13),
                  ),
                ],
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

  Future<void> _shareInvite(
    BuildContext context,
    String token,
    AccessLevel level,
  ) async {
    final org = sl<SessionService>().organization?.name ?? 'Aqar Manager';
    final text = 'invite_share_text'.tr(
      namedArgs: {
        'org': org,
        'role': level.labelKey.tr(),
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

class _PropertyCheck extends StatelessWidget {
  const _PropertyCheck({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              selected ? PhosphorIconsFill.checkSquare : PhosphorIconsRegular.square,
              color: selected
                  ? AppColors.accent(context)
                  : AppColors.mutedText(context),
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  color: AppColors.titleText(context),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

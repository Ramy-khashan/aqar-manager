import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/app_controller/app_controller_bloc.dart';
import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/model/app_models.dart';
import '../../../../core/repository/apis/auth_apis.dart';
import '../../navbar/controller/navbar_refresh.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/session_service.dart';
import '../controller/settings_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (p, c) =>
          p.pendingLocale != c.pendingLocale ||
          p.pendingTheme != c.pendingTheme ||
          p.loggedOut != c.loggedOut ||
          p.errorMsg != c.errorMsg,
      listener: (context, state) async {
        if (state.pendingLocale != null) {
          await context.setLocale(Locale(state.pendingLocale!));
        }
        if (state.pendingTheme != null && context.mounted) {
          AppControllerBloc.get(
            context,
          ).add(AppControllerThemeChanged(state.pendingTheme!));
        }
        if (state.errorMsg != null && state.status == RequestStatus.failed) {
          AppToast(state.errorMsg!.tr());
        }
        if (state.loggedOut && context.mounted) {
          RouterHandler.navigate(
            context,
            AppRouterKeys.signIn,
            routerType: RouterType.goName,
          );
        }
      },
      builder: (context, state) {
        final bloc = SettingsBloc.get(context);
        final session = sl<SessionService>();
        final user = session.user;
        final org = session.organization;
        final themeMode = context.watch<AppControllerBloc>().state.themeMode;
        final locale = context.locale.languageCode;
        return ListView(
          padding: context.responsivePadding,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.radius),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                      child: const Icon(
                        PhosphorIconsFill.user,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    SizedBox(width: 12.width),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName.isNotEmpty == true
                                ? user!.fullName
                                : 'AQAR MANAGER',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          if (user?.email != null)
                            Text(
                              user!.email,
                              style: TextStyle(color: AppColors.mutedText(context)),
                            ),
                          if (org != null) ...[
                            SizedBox(height: 4.height),
                            Text(
                              [
                                org.name,
                                (org.level ?? AccessLevel.owner).labelKey.tr(),
                                if (org.jobTitle?.isNotEmpty == true) org.jobTitle!,
                              ].join(' • '),
                              style: TextStyle(
                                color: AppColors.accent(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(),
            SizedBox(height: 16.height),
            AppSectionTitle('appearance'.tr()),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(PhosphorIconsRegular.translate),
                    title: Text('language'.tr()),
                    subtitle: Text(_languageLabel(locale)),
                    trailing: const Icon(PhosphorIconsRegular.caretRight, size: 16),
                    onTap: () async {
                      final next = await _pick(
                        context,
                        title: 'choose_language'.tr(),
                        options: const [
                          ('ar', 'العربية'),
                          ('en', 'English'),
                          ('fr', 'Français'),
                        ],
                      );
                      if (next != null) bloc.add(SettingsLocaleSelected(next));
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(PhosphorIconsRegular.palette),
                    title: Text('theme'.tr()),
                    subtitle: Text(_themeLabel(themeMode)),
                    trailing: const Icon(PhosphorIconsRegular.caretRight, size: 16),
                    onTap: () async {
                      final next = await _pick(
                        context,
                        title: 'choose_theme'.tr(),
                        options: [
                          ('light', 'theme_light'.tr()),
                          ('dark', 'theme_dark'.tr()),
                          ('system', 'theme_system'.tr()),
                        ],
                      );
                      if (next != null) bloc.add(SettingsThemeSelected(next));
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.height),
            AppSectionTitle('data_section'.tr()),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(PhosphorIconsRegular.arrowsClockwise),
                    title: Text('sync_status'.tr()),
                    subtitle: Text(
                      '${'pending_sync'.tr()}: ${state.pendingCount}',
                    ),
                    trailing: const Icon(PhosphorIconsRegular.caretRight, size: 16),
                    onTap: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.syncStatus,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(PhosphorIconsRegular.archive),
                    title: Text('archive'.tr()),
                    trailing: const Icon(PhosphorIconsRegular.caretRight, size: 16),
                    onTap: () =>
                        RouterHandler.navigate(context, AppRouterKeys.archive),
                  ),
                  if (session.hasMultipleOrgs) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(PhosphorIconsRegular.briefcase),
                      title: Text('switch_org'.tr()),
                      subtitle: Text('my_orgs'.tr()),
                      trailing: const Icon(PhosphorIconsRegular.caretRight, size: 16),
                      onTap: () => _switchOrg(context, session),
                    ),
                  ],
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(PhosphorIconsRegular.envelopeSimple),
                    title: Text('accept_invite'.tr()),
                    subtitle: Text('invite_token'.tr()),
                    trailing: const Icon(PhosphorIconsRegular.caretRight, size: 16),
                    onTap: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.acceptInvite,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.height),
            AppSectionTitle('account'.tr()),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(PhosphorIconsRegular.signOut, color: AppColors.error),
                    title: Text(
                      'logout'.tr(),
                      style: const TextStyle(color: AppColors.error),
                    ),
                    onTap: () => bloc.add(const SettingsLoggedOut()),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(PhosphorIconsRegular.userMinus, color: AppColors.error),
                    title: Text(
                      'delete_account'.tr(),
                      style: const TextStyle(color: AppColors.error),
                    ),
                    subtitle: Text('delete_account_hint'.tr()),
                    onTap: state.status == RequestStatus.loading
                        ? null
                        : () => _deleteAccount(context, bloc),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.height),
          ],
        );
      },
    );
  }

  Future<void> _switchOrg(BuildContext context, SessionService session) async {
    final picked = await _pick(
      context,
      title: 'switch_org'.tr(),
      options: session.orgs.map((o) => (o.id, o.name)).toList(),
    );
    if (picked == null || picked == session.organization?.id) return;
    await AuthApis.switchOrg(picked);
    NavbarRefresh.reload();
  }

  Future<void> _deleteAccount(BuildContext context, SettingsBloc bloc) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('delete_account'.tr()),
        content: Text('delete_account_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('delete_account'.tr()),
          ),
        ],
      ),
    );
    if (ok == true) bloc.add(const SettingsAccountDeleted());
  }

  String _languageLabel(String code) {
    return switch (code) {
      'en' => 'English',
      'fr' => 'Français',
      _ => 'العربية',
    };
  }

  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'theme_light'.tr(),
      ThemeMode.dark => 'theme_dark'.tr(),
      ThemeMode.system => 'theme_system'.tr(),
    };
  }

  Future<String?> _pick(
    BuildContext context, {
    required String title,
    required List<(String, String)> options,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.accent(ctx),
                ),
              ),
              const SizedBox(height: 8),
              ...options.map(
                (o) => ListTile(
                  title: Text(o.$2),
                  onTap: () => Navigator.pop(ctx, o.$1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

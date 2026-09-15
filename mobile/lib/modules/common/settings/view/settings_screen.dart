import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/app_controller/app_controller_bloc.dart';
import '../../../../config/router/app_router_keys.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../controller/settings_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (p, c) =>
          p.pendingLocale != c.pendingLocale ||
          p.pendingTheme != c.pendingTheme ||
          p.loggedOut != c.loggedOut,
      listener: (context, state) async {
        if (state.pendingLocale != null) {
          await context.setLocale(Locale(state.pendingLocale!));
        }
        if (state.pendingTheme != null && context.mounted) {
          AppControllerBloc.get(context).add(AppControllerThemeChanged(state.pendingTheme!));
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
        return ListView(
          children: [
            ListTile(
              title: Text('language'.tr()),
              subtitle: Text(context.locale.languageCode),
              onTap: () async {
                final next = await showModalBottomSheet<String>(
                  context: context,
                  builder: (ctx) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(title: const Text('العربية'), onTap: () => Navigator.pop(ctx, 'ar')),
                      ListTile(title: const Text('English'), onTap: () => Navigator.pop(ctx, 'en')),
                      ListTile(title: const Text('Français'), onTap: () => Navigator.pop(ctx, 'fr')),
                    ],
                  ),
                );
                if (next != null) bloc.add(SettingsLocaleSelected(next));
              },
            ),
            ListTile(
              title: Text('theme'.tr()),
              onTap: () async {
                final next = await showModalBottomSheet<String>(
                  context: context,
                  builder: (ctx) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(title: Text('theme_light'.tr()), onTap: () => Navigator.pop(ctx, 'light')),
                      ListTile(title: Text('theme_dark'.tr()), onTap: () => Navigator.pop(ctx, 'dark')),
                      ListTile(title: Text('theme_system'.tr()), onTap: () => Navigator.pop(ctx, 'system')),
                    ],
                  ),
                );
                if (next != null) bloc.add(SettingsThemeSelected(next));
              },
            ),
            ListTile(
              title: Text('sync_status'.tr()),
              subtitle: Text('${state.pendingCount}'),
              onTap: () => RouterHandler.navigate(context, AppRouterKeys.syncStatus),
            ),
            ListTile(
              title: Text('accept_invite'.tr()),
              onTap: () => RouterHandler.navigate(context, AppRouterKeys.acceptInvite),
            ),
            ListTile(
              title: Text('logout'.tr()),
              onTap: () => bloc.add(const SettingsLoggedOut()),
            ),
          ],
        );
      },
    );
  }
}

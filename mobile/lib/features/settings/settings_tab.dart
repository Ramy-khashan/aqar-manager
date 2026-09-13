import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aqar_manager/features/auth/session.dart';

class ThemeModeNotifier extends Notifier<String> {
  @override
  String build() {
    Future.microtask(() async {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getString('themeMode') ?? 'system';
    });
    return 'system';
  }

  Future<void> setMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode);
    state = mode;
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, String>(ThemeModeNotifier.new);

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      children: [
        ListTile(
          title: Text('language'.tr()),
          subtitle: Text(context.locale.languageCode),
          onTap: () async {
            final next = await showModalBottomSheet<Locale>(
              context: context,
              builder: (ctx) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(title: const Text('العربية'), onTap: () => Navigator.pop(ctx, const Locale('ar'))),
                  ListTile(title: const Text('English'), onTap: () => Navigator.pop(ctx, const Locale('en'))),
                  ListTile(title: const Text('Français'), onTap: () => Navigator.pop(ctx, const Locale('fr'))),
                ],
              ),
            );
            if (next != null && context.mounted) await context.setLocale(next);
          },
        ),
        ListTile(
          title: Text('theme'.tr()),
          onTap: () async {
            if (!context.mounted) return;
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
            if (next != null) await ref.read(themeModeProvider.notifier).setMode(next);
          },
        ),
        ListTile(
          title: Text('sync_status'.tr()),
          onTap: () => context.push('/settings/sync'),
        ),
        ListTile(
          title: Text('logout'.tr()),
          onTap: () => ref.read(sessionProvider.notifier).logout(),
        ),
      ],
    );
  }
}

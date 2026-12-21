import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../controller/settings_bloc.dart';

class SyncStatusScreen extends StatelessWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text('sync_status'.tr())),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(PhosphorIconsRegular.cloudArrowUp, color: AppColors.primary),
                  title: Text('pending_sync'.tr()),
                  trailing: Text(
                    '${state.pendingCount}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(PhosphorIconsRegular.warningCircle, color: AppColors.error),
                  title: Text('retry'.tr()),
                  trailing: Text(
                    '${state.failedCount}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'retry_all'.tr(),
                onPressed: () =>
                    SettingsBloc.get(context).add(const SettingsSyncRequested()),
              ),
            ],
          ),
        );
      },
    );
  }
}

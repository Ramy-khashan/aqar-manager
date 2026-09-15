import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
              ListTile(title: Text('pending_sync'.tr()), trailing: Text('${state.pendingCount}')),
              ListTile(title: Text('retry'.tr()), trailing: Text('${state.failedCount}')),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    SettingsBloc.get(context).add(const SettingsSyncRequested()),
                child: Text('retry_all'.tr()),
              ),
            ],
          ),
        );
      },
    );
  }
}

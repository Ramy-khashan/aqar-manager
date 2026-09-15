import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../controller/language_bloc.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LanguageBloc, LanguageState>(
      listener: (context, state) async {
        if (state.status == RequestStatus.success) {
          await context.setLocale(Locale(state.code));
          if (context.mounted) {
            RouterHandler.navigate(
              context,
              AppRouterKeys.signIn,
              routerType: RouterType.goName,
            );
          }
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Icon(Icons.language, size: 64, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text('choose_language'.tr(), style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  _item(context, 'العربية', 'ar'),
                  _item(context, 'English', 'en'),
                  _item(context, 'Français', 'fr'),
                ].animate(interval: 80.ms).fadeIn().slideX(begin: 0.08),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _item(BuildContext context, String label, String code) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => LanguageBloc.get(context).add(LanguageSelected(code)),
      ),
    );
  }
}

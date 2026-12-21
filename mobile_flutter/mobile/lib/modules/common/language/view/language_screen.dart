import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/responsive.dart';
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
              AppRouterKeys.onboarding,
              routerType: RouterType.goName,
            );
          }
        }
      },
      builder: (context, state) {
        return AuthScaffold(
          title: 'choose_language'.tr(),
          child: Column(
            children: [
              _item(context, 'العربية', 'ar'),
              _item(context, 'English', 'en'),
              _item(context, 'Français', 'fr'),
            ].animate(interval: 80.ms).fadeIn().slideX(begin: 0.08),
          ),
        );
      },
    );
  }

  Widget _item(BuildContext context, String label, String code) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.height),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.radius),
        child: ListTile(
          title: Text(label, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700)),
          trailing: const Icon(PhosphorIconsRegular.caretRight, color: AppColors.muted),
          onTap: () => LanguageBloc.get(context).add(LanguageSelected(code)),
        ),
      ),
    );
  }
}

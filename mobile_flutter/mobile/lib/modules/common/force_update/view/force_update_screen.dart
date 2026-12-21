import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/functions/responsive.dart';

class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({super.key, required this.message, this.link});

  final String message;
  final String? link;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: context.responsivePadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppLogo(size: 96),
              SizedBox(height: 24.height),
              Text(
                'force_update_title'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.accent(context),
                  fontWeight: FontWeight.w800,
                  fontSize: context.responsiveFontScale(22),
                ),
              ),
              SizedBox(height: 12.height),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedText(context)),
              ),
              SizedBox(height: 28.height),
              AppButton(
                label: 'update_now'.tr(),
                onPressed: link == null || link!.isEmpty
                    ? null
                    : () => launchUrl(
                          Uri.parse(link!),
                          mode: LaunchMode.externalApplication,
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

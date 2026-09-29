import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/functions/responsive.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: context.responsivePadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppLogo(size: 96),
              SizedBox(height: 24.height),
              Text(
                'maintenance_title'.tr(),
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
            ],
          ),
        ),
      ),
    );
  }
}

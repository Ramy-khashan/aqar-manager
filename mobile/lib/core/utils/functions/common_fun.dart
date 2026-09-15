import 'package:flutter/material.dart';

import '../../../aqar_app.dart';
import '../constants/app_colors.dart';
import '../constants/app_enums.dart';

class AppToast {
  AppToast(
    String? message, {
    ToastStates state = ToastStates.error,
  }) {
    final text = (message ?? '').trim();
    if (text.isEmpty) return;
    final messenger = AqarApp.messengerKey.currentState;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          backgroundColor: switch (state) {
            ToastStates.success => AppColors.success,
            ToastStates.warning => AppColors.warning,
            ToastStates.info => AppColors.info,
            ToastStates.error => AppColors.error,
          },
        ),
      );
  }
}

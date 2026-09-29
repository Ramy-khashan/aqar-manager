import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../aqar_app.dart';
import '../constants/app_colors.dart';
import '../constants/app_enums.dart';

/// Short human money form, e.g. 780000 -> "٧٨٠ ألف" / "780K".
String shortMoney(num value) {
  final v = value.abs();
  if (v >= 1000000) {
    final n = value / 1000000;
    return '${_trim(n)} ${'million_short'.tr()}';
  }
  if (v >= 1000) {
    final n = value / 1000;
    return '${_trim(n)} ${'thousand_short'.tr()}';
  }
  return _trim(value);
}

String _trim(num n) {
  final rounded = (n * 10).round() / 10;
  return rounded % 1 == 0
      ? rounded.toInt().toString()
      : rounded.toStringAsFixed(1);
}

String shortDate(BuildContext context, DateTime date) =>
    DateFormat('d MMM', context.locale.languageCode).format(date);

/// Invitation tokens are 24 random bytes as hex (48 characters). People
/// usually paste the whole WhatsApp message, so we pull the hex out of it.
String parseInviteToken(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  if (RegExp(r'^[a-f0-9]{32,64}$', caseSensitive: false).hasMatch(trimmed)) {
    return trimmed.toLowerCase();
  }
  final matches = RegExp(r'[a-f0-9]{32,64}', caseSensitive: false).allMatches(trimmed);
  if (matches.isEmpty) return trimmed;
  return matches.last.group(0)!.toLowerCase();
}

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

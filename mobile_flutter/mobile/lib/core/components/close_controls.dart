import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';

import '../utils/constants/app_colors.dart';
import '../utils/functions/common_fun.dart';
import '../utils/functions/responsive.dart';

/// Shown at the top of anything closed, so nobody wonders why the buttons went.
class ClosedBanner extends StatelessWidget {
  const ClosedBanner({super.key, this.closedAt});
  final DateTime? closedAt;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.titleText(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.width, vertical: 10.height),
      decoration: BoxDecoration(
        color: AppColors.background(context),
        border: Border.all(color: AppColors.border(context)),
        borderRadius: BorderRadius.circular(14.radius),
      ),
      child: Row(
        children: [
          Icon(PhosphorIconsRegular.lock, size: 18, color: ink),
          SizedBox(width: 8.width),
          Expanded(
            child: Text(
              closedAt == null
                  ? 'closed_banner'.tr()
                  : '${'closed_banner'.tr()} • ${'closed_on'.tr(args: [shortDate(context, closedAt!)])}',
              style: TextStyle(color: ink, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wide "done, close it" / "reopen" button.
class CloseToggleButton extends StatelessWidget {
  const CloseToggleButton({
    super.key,
    required this.isClosed,
    required this.onPressed,
  });

  final bool isClosed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(isClosed ? PhosphorIconsRegular.lockOpen : PhosphorIconsRegular.checkCircle),
      label: Text((isClosed ? 'reopen_item' : 'close_item').tr()),
      style: OutlinedButton.styleFrom(
        minimumSize: Size(double.infinity, 48.height),
        foregroundColor: AppColors.titleText(context),
        side: BorderSide(color: AppColors.border(context)),
      ),
    );
  }
}

/// Asks before locking, and before unlocking. Returns false if dismissed.
Future<bool> confirmCloseAction(
  BuildContext context, {
  required String messageKey,
  required String name,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(messageKey.tr(args: [name])),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('cancel'.tr()),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text('confirm'.tr()),
        ),
      ],
    ),
  );
  return ok ?? false;
}

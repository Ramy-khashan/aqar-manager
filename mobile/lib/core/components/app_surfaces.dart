import 'package:flutter/material.dart';

import '../utils/constants/app_colors.dart';
import 'building_progress.dart';

/// Alert card with the diagonal caution stripe down its leading edge.
class HazardCard extends StatelessWidget {
  const HazardCard({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: 8, child: _HazardStripe()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.titleText(context),
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                    if (actionLabel != null && onAction != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: AppLinkButton(label: actionLabel!, onPressed: onAction!),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HazardStripe extends StatelessWidget {
  const _HazardStripe();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StripePainter());
  }
}

class _StripePainter extends CustomPainter {
  static const _dark = Color(0xFF101B2D);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.tape);
    final paint = Paint()
      ..color = _dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    for (var y = -size.width; y < size.height + size.width; y += 12) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - size.width), paint);
    }
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) => false;
}

/// Text-only accent button used inline inside cards and headers.
class AppLinkButton extends StatelessWidget {
  const AppLinkButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.accent(context),
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

/// Compact pill action. Filled with ink by default, outlined when [outlined].
class AppPillButton extends StatelessWidget {
  const AppPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = outlined ? AppColors.titleText(context) : AppColors.onInkFill(context);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 17, color: fg), const SizedBox(width: 6)],
        Text(
          label,
          style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ],
    );
    return Material(
      color: outlined ? Colors.transparent : AppColors.inkFill(context),
      shape: StadiumBorder(
        side: outlined
            ? BorderSide(color: AppColors.border(context))
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          child: child,
        ),
      ),
    );
  }
}

/// 6px rounded track used for budget and completion ratios.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.color});
  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1).toDouble(),
        minHeight: 6,
        color: color ?? AppColors.accent(context),
        backgroundColor: AppColors.border(context),
      ),
    );
  }
}

/// Initial-letter circle. [small] variant is the blue one used in feeds.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.small = false});
  final String name;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().isEmpty ? '؟' : name.trim().characters.first;
    final size = small ? 32.0 : 40.0;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: small ? AppColors.accent(context) : AppColors.inkFill(context),
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: small ? AppColors.onAccent(context) : AppColors.onInkFill(context),
          fontWeight: FontWeight.w700,
          fontSize: small ? 12 : 15,
        ),
      ),
    );
  }
}

/// Bordered circular icon button used in headers.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: AppColors.cardColor(context),
        shape: CircleBorder(side: BorderSide(color: AppColors.border(context))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 19, color: AppColors.titleText(context)),
          ),
        ),
      ),
    );
  }
}

/// One entry in the vertical stage timeline: a colored node on a rail.
class TimelineEntry extends StatelessWidget {
  const TimelineEntry({
    super.key,
    required this.title,
    required this.state,
    this.tag,
    this.detail,
    this.trailing,
    this.isLast = false,
    this.onTap,
  });

  final String title;
  final FloorState state;
  final String? tag;
  final String? detail;
  final Widget? trailing;
  final bool isLast;
  final VoidCallback? onTap;

  Color _color(BuildContext context) => switch (state) {
        FloorState.done => AppColors.ok(context),
        FloorState.progress => AppColors.accent(context),
        FloorState.late => AppColors.danger(context),
        FloorState.todo => AppColors.mutedText(context),
      };

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    final filled = state != FloorState.todo;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                const SizedBox(height: 5),
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? color : AppColors.background(context),
                    border: Border.all(
                      color: filled ? color : AppColors.border(context),
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: AppColors.border(context)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 4 : 20, right: 2, left: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.titleText(context),
                            ),
                          ),
                        ),
                        if (trailing != null) trailing!,
                      ],
                    ),
                    if (tag != null)
                      Text(
                        tag!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Activity / notification row: avatar, text, and an unread dot.
class FeedRow extends StatelessWidget {
  const FeedRow({
    super.key,
    required this.author,
    required this.text,
    this.meta,
    this.unread = false,
    this.onTap,
    this.trailing,
  });

  final String author;
  final String text;
  final String? meta;
  final bool unread;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border(context))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(name: author, small: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (unread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsetsDirectional.only(end: 6, top: 6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.accent(context),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          text,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.titleText(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (meta != null)
                    Text(
                      meta!,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText(context),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// Large screen title with optional subtitle and trailing action.
class AppPageTitle extends StatelessWidget {
  const AppPageTitle(this.title, {super.key, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.titleText(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                  height: 1.2,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: AppColors.mutedText(context),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Small heading above a list section.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.titleText(context),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

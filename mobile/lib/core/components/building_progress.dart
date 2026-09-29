import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/constants/app_colors.dart';

enum FloorState { done, progress, todo, late }

class BuildingFloor {
  const BuildingFloor({required this.label, required this.state});
  final String label;
  final FloorState state;
}

/// Stacked floors that read as a building under construction: the ground floor
/// is the first stage, and the tower grows upward as stages complete.
class BuildingProgress extends StatelessWidget {
  const BuildingProgress({
    super.key,
    required this.floors,
    this.width = 64,
    this.height = 84,
    this.showLabels = false,
  });

  final List<BuildingFloor> floors;
  final double width;
  final double height;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _BuildingPainter(
          floors: floors,
          showLabels: showLabels,
          ink: AppColors.titleText(context),
          line: AppColors.border(context),
          muted: AppColors.mutedText(context),
          surface: AppColors.cardColor(context),
          accent: AppColors.accent(context),
          onAccent: AppColors.onAccent(context),
          ok: AppColors.ok(context),
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

class _BuildingPainter extends CustomPainter {
  _BuildingPainter({
    required this.floors,
    required this.showLabels,
    required this.ink,
    required this.line,
    required this.muted,
    required this.surface,
    required this.accent,
    required this.onAccent,
    required this.ok,
    required this.textDirection,
  });

  final List<BuildingFloor> floors;
  final bool showLabels;
  final Color ink;
  final Color line;
  final Color muted;
  final Color surface;
  final Color accent;
  final Color onAccent;
  final Color ok;
  final TextDirection textDirection;

  static const _hazardDark = Color(0xFF101B2D);

  @override
  void paint(Canvas canvas, Size size) {
    if (floors.isEmpty) {
      _paintGround(canvas, size);
      return;
    }

    const sidePad = 10.0;
    const groundGap = 8.0;
    const floorGap = 6.0;
    final usable = size.height - groundGap;
    final slot = usable / floors.length;
    final floorHeight = math.max(4.0, slot - floorGap);
    final bodyWidth = math.max(8.0, size.width - sidePad * 2);

    for (var i = 0; i < floors.length; i++) {
      final floor = floors[i];
      final top = size.height - groundGap - (i + 1) * slot + floorGap / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(sidePad, top, bodyWidth, floorHeight),
        const Radius.circular(4),
      );
      _paintFloor(canvas, rect, floor.state);
      if (showLabels && floorHeight >= 18) {
        _paintLabel(canvas, rect, floor);
      }
    }

    _paintGround(canvas, size);
  }

  void _paintFloor(Canvas canvas, RRect rect, FloorState state) {
    switch (state) {
      case FloorState.done:
        canvas.drawRRect(rect, Paint()..color = ok);
      case FloorState.progress:
        canvas.drawRRect(rect, Paint()..color = accent);
      case FloorState.late:
        canvas.save();
        canvas.clipRRect(rect);
        _paintHazard(canvas, rect.outerRect);
        canvas.restore();
      case FloorState.todo:
        canvas.drawRRect(
          rect,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
  }

  /// Diagonal caution stripes, the same 45° pattern used for delay warnings.
  void _paintHazard(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, Paint()..color = AppColors.tape);
    final paint = Paint()
      ..color = _hazardDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    const step = 14.0;
    for (var x = rect.left - rect.height; x < rect.right + rect.height; x += step) {
      canvas.drawLine(
        Offset(x, rect.bottom),
        Offset(x + rect.height, rect.top),
        paint,
      );
    }
  }

  void _paintLabel(Canvas canvas, RRect rect, BuildingFloor floor) {
    final color = switch (floor.state) {
      FloorState.done => Colors.white,
      FloorState.progress => onAccent,
      FloorState.late => _hazardDark,
      FloorState.todo => muted,
    };
    final painter = TextPainter(
      text: TextSpan(
        text: floor.label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: textDirection,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: rect.width - 16);

    final center = rect.outerRect.center;
    if (floor.state == FloorState.late) {
      // Stripes would swallow the text, so sit it on a plate.
      final plate = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: painter.width + 24,
          height: math.min(rect.height - 4, 22),
        ),
        const Radius.circular(11),
      );
      canvas.drawRRect(plate, Paint()..color = surface);
    }
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  void _paintGround(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, size.height - 6, size.width - 4, 3),
        const Radius.circular(2),
      ),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(_BuildingPainter old) =>
      old.showLabels != showLabels ||
      old.ink != ink ||
      old.accent != accent ||
      old.floors.length != floors.length ||
      !_sameFloors(old.floors, floors);

  static bool _sameFloors(List<BuildingFloor> a, List<BuildingFloor> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].state != b[i].state || a[i].label != b[i].label) return false;
    }
    return true;
  }
}

FloorState floorStateFor({required String status, DateTime? deadline}) {
  if (status == 'completed') return FloorState.done;
  final overdue = deadline != null && deadline.isBefore(DateTime.now());
  if (overdue) return FloorState.late;
  if (status == 'in_progress') return FloorState.progress;
  return FloorState.todo;
}

import 'package:flutter/material.dart';

/// Palette mirrors the HTML reference: navy ink on a cool grey shell,
/// one blue accent, and hazard yellow reserved for delays.
class AppColors {
  // Light
  static const bg = Color(0xFFECEEEF);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF101B2D);
  static const muted = Color(0xFF5F6B7A);
  static const primary = Color(0xFF1B5E9B);
  static const onPrimary = Color(0xFFFFFFFF);
  static const line = Color(0xFFD9DDE1);

  // Dark
  static const bgDark = Color(0xFF0C131C);
  static const surfaceDark = Color(0xFF141E2B);
  static const inkDark = Color(0xFFE9EEF4);
  static const mutedDark = Color(0xFF8C9AAB);
  static const primaryDark = Color(0xFF5AA9F0);
  static const onPrimaryDark = Color(0xFF08131F);
  static const lineDark = Color(0xFF233043);

  // Shared
  static const tape = Color(0xFFF5B700);
  static const error = Color(0xFFD8352A);
  static const errorDark = Color(0xFFFF6B5E);
  static const success = Color(0xFF2E8B57);
  static const successDark = Color(0xFF4CC38A);
  static const warning = tape;

  /// Kept so older call sites keep compiling; both resolve to the accent.
  static const gold = tape;
  static const info = primary;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color accent(BuildContext context) =>
      isDark(context) ? primaryDark : primary;

  static Color onAccent(BuildContext context) =>
      isDark(context) ? onPrimaryDark : onPrimary;

  static Color titleText(BuildContext context) =>
      isDark(context) ? inkDark : ink;

  static Color mutedText(BuildContext context) =>
      isDark(context) ? mutedDark : muted;

  static Color background(BuildContext context) =>
      isDark(context) ? bgDark : bg;

  static Color cardColor(BuildContext context) =>
      isDark(context) ? surfaceDark : surface;

  static Color menu(BuildContext context) => cardColor(context);

  static Color border(BuildContext context) =>
      isDark(context) ? lineDark : line;

  static Color fieldFill(BuildContext context) => background(context);

  static Color fieldText(BuildContext context) => titleText(context);

  static Color fieldBorder(BuildContext context) => border(context);

  static Color track(BuildContext context) => border(context);

  static Color danger(BuildContext context) =>
      isDark(context) ? errorDark : error;

  static Color ok(BuildContext context) =>
      isDark(context) ? successDark : success;

  /// Solid ink button background; flips to the light ink in dark mode so the
  /// "filled" button stays the highest-contrast element on screen.
  static Color inkFill(BuildContext context) =>
      isDark(context) ? inkDark : ink;

  static Color onInkFill(BuildContext context) =>
      isDark(context) ? bgDark : bg;

  static Color stageColor(BuildContext context, String? status) {
    switch (status) {
      case 'completed':
      case 'done':
        return ok(context);
      case 'in_progress':
      case 'prog':
        return accent(context);
      case 'late':
      case 'overdue':
        return danger(context);
      default:
        return mutedText(context);
    }
  }

  static Color budgetColor(String? status) {
    switch (status) {
      case 'green':
        return success;
      case 'yellow':
        return warning;
      case 'red':
        return error;
      default:
        return primary;
    }
  }
}

class AppImages {
  static const logo = 'assets/images/logo.png';
}

class AppGradients {
  static const auth = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF16283E), Color(0xFF101B2D), Color(0xFF0A1220)],
  );

  static const splash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B5E9B), Color(0xFF101B2D)],
  );
}

import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF0A5C56);
  static const primaryDark = Color(0xFF043E3A);
  static const primaryDeep = Color(0xFF022825);
  static const gold = Color(0xFFD4AF37);
  static const secondary = gold;
  static const success = Color(0xFF3DDC97);
  static const warning = Color(0xFFE8B923);
  static const error = Color(0xFFE85D4C);
  static const info = Color(0xFF4DB6C6);
  static const cream = Color(0xFFF3EBDA);
  static const cardDark = Color(0xFF0E4F4A);
  static const field = Colors.white;
  static const ink = Color(0xFF0E2F2C);
  static const inkMuted = Color(0xFF4F6A65);
  static const lightCard = Color(0xFFFFFFFF);
  static const darkField = Color(0xFF0C3834);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color accent(BuildContext context) => isDark(context) ? gold : primary;

  static Color mutedText(BuildContext context) =>
      isDark(context) ? const Color(0xC4FFFFFF) : inkMuted;

  static Color titleText(BuildContext context) =>
      isDark(context) ? Colors.white : ink;

  static Color fieldFill(BuildContext context) =>
      isDark(context) ? darkField : Colors.white;

  static Color fieldText(BuildContext context) =>
      isDark(context) ? Colors.white : ink;

  static Color fieldBorder(BuildContext context) =>
      isDark(context) ? const Color(0x66D4AF37) : const Color(0x3D0A5C56);

  static Color menu(BuildContext context) =>
      isDark(context) ? const Color(0xFF114843) : Colors.white;

  static Color track(BuildContext context) =>
      isDark(context) ? Colors.white12 : const Color(0x220A5C56);

  static Color cardColor(BuildContext context) =>
      isDark(context) ? cardDark : lightCard;

  static Color budgetColor(String? status) {
    switch (status) {
      case 'green':
        return success;
      case 'yellow':
        return warning;
      case 'red':
        return error;
      default:
        return info;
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
    colors: [Color(0xFF0B5A54), Color(0xFF04332F), Color(0xFF021F1D)],
  );

  static const splash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0E6B64), Color(0xFF043E3A)],
  );
}

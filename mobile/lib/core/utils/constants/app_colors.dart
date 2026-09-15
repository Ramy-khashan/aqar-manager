import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF1F6B4A);
  static const secondary = Color(0xFFC4A35A);
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);
  static const error = Color(0xFFC62828);
  static const info = Color(0xFF1565C0);
  static const cream = Color(0xFFF6F4EF);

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

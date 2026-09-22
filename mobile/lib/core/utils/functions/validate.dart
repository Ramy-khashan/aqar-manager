import 'package:easy_localization/easy_localization.dart';

class Validators {
  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'validation_required'.tr();
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value!.trim())) {
      return 'validation_email'.tr();
    }
    return null;
  }

  static String? password(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value!.length < 8) return 'validation_password'.tr();
    return null;
  }

  static String? passwordMatch(String? value, String other) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value != other) return 'validation_password_match'.tr();
    return null;
  }
}

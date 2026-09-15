import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'aqar_app.dart';
import 'core/utils/constants/storage_keys.dart';
import 'core/utils/functions/preference_utils.dart';
import 'core/utils/functions/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initService();
  final savedLocale =
      sl<PreferenceUtils>().getString(StorageKeys.locale) ?? 'ar';
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: Locale(savedLocale),
      child: const AqarApp(),
    ),
  );
}

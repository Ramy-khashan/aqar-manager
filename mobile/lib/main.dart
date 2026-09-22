import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'aqar_app.dart';
import 'core/utils/constants/storage_keys.dart';
import 'core/utils/functions/fcm_service.dart';
import 'core/utils/functions/preference_utils.dart';
import 'core/utils/functions/print_state.dart';
import 'core/utils/functions/responsive.dart';
import 'core/utils/functions/service_locator.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  Bloc.observer = AppBlocObserver();
  await Future.wait([
    EasyLocalization.ensureInitialized(),
    initScreenUtils(),
  ]);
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

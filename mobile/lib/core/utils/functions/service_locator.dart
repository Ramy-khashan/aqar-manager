import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/app_controller/app_controller_bloc.dart';
import '../../storage/local_db.dart';
import '../../sync/sync_service.dart';
import '../constants/app_config.dart';
import 'fcm_service.dart';
import 'notification_service.dart';
import 'preference_utils.dart';
import 'remote_config_service.dart';
import 'session_service.dart';

final sl = GetIt.instance;

Future<void> initService() async {
  await Hive.initFlutter();
  await LocalDb.init();
  final prefs = PreferenceUtils();
  await prefs.init();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    // ignore: deprecated_member_use
    anonKey: AppConfig.supabaseAnonKey,
  );

  sl.registerSingleton<PreferenceUtils>(prefs);
  sl.registerSingleton<SessionService>(SessionService());
  sl.registerSingleton<LocalDb>(LocalDb());
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  sl.registerLazySingleton<AppControllerBloc>(() => AppControllerBloc());
  sl.registerLazySingleton<NotificationService>(
    () => NotificationService.instance,
  );
  sl.registerLazySingleton<FcmService>(() => FcmService());
  sl.registerLazySingleton<RemoteConfigService>(() => RemoteConfigService());
  sl.registerLazySingleton<SyncService>(() => SyncService());
  await sl<NotificationService>().init();
  await sl<FcmService>().init();
}

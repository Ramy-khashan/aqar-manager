import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../aqar_app.dart';
import '../../../config/router/app_router_keys.dart';
import '../../model/app_models.dart';
import '../constants/app_enums.dart';
import 'common_fun.dart';
import 'router_handler.dart';
import 'service_locator.dart';
import 'session_service.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  RealtimeChannel? _channel;
  void Function(Map<String, dynamic> data)? onOpened;

  static const _channelId = 'aqar_main_channel';

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (response) {
        onOpened?.call({'payload': response.payload});
      },
    );
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'Aqar Notifications',
        description: 'Property alerts, tasks, invitations and deadlines',
        importance: Importance.high,
      ),
    );
    await androidPlugin?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> subscribe() async {
    await _channel?.unsubscribe();
    final userId = sl<SessionService>().user?.id;
    if (userId == null) return;
    final client = sl<SupabaseClient>();
    _channel = client.channel('notifications-$userId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: userId,
        ),
        callback: (payload) {
          final map = Map<String, dynamic>.from(payload.newRecord);
          final model = NotificationModel.fromMap(map);
          unawaited(
            show(
              id: model.id.hashCode,
              title: model.title,
              body: model.body,
              payload: model.relatedEntityId,
            ),
          );
        },
      )
      ..subscribe();
  }

  Future<void> unsubscribe() async {
    await _channel?.unsubscribe();
    _channel = null;
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) {
    return _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Aqar Notifications',
          channelDescription: 'Property alerts, tasks, invitations and deadlines',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  void openFromPayload(String? payload) {
    final context = AqarApp.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    if (payload == null || payload.isEmpty) {
      RouterHandler.navigate(context, AppRouterKeys.notification);
      return;
    }
    AppToast(payload, state: ToastStates.info);
    RouterHandler.navigate(context, AppRouterKeys.notification);
  }
}

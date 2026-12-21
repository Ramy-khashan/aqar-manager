import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../firebase_options.dart';
import '../../repository/apis/auth_apis.dart';
import 'notification_service.dart';
import 'print_state.dart';
import 'service_locator.dart';
import 'session_service.dart';

class FcmService {
  FcmService();

  final _messaging = FirebaseMessaging.instance;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;
  String? token;

  Future<void> init() async {
    try {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        for (var i = 0; i < 8; i++) {
          final apns = await _messaging.getAPNSToken();
          if (apns != null) break;
          await Future<void>.delayed(const Duration(milliseconds: 400));
        }
      }
      token = await _messaging.getToken();
      printState('FCM token=${token != null}');
      _tokenSub ??= _messaging.onTokenRefresh.listen((value) {
        token = value;
        unawaited(syncToken());
      });
      _foregroundSub ??= FirebaseMessaging.onMessage.listen(_onForeground);
      _openedSub ??= FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);
      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        _onOpened(initial);
      }
    } catch (e, st) {
      printState('FCM init failed $e');
      printState(st);
    }
  }

  Future<void> syncToken() async {
    final uid = sl<SessionService>().user?.id;
    final value = token;
    if (uid == null || value == null || value.isEmpty) return;
    await AuthApis.updateProfile({'fcm_token': value});
  }

  Future<void> clearToken() async {
    try {
      if (sl<SessionService>().user?.id != null) {
        await AuthApis.updateProfile({'fcm_token': null});
      }
    } catch (e) {
      printState('FCM clear profile token failed $e');
    }
    try {
      await _messaging.deleteToken();
    } catch (e) {
      printState('FCM deleteToken failed $e');
    }
    token = null;
  }

  void _onForeground(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    unawaited(
      sl<NotificationService>().show(
        id: message.hashCode,
        title: notification.title ?? 'Aqar Manager',
        body: notification.body ?? '',
        payload: message.data['relatedEntityId']?.toString() ??
            message.data['notificationId']?.toString(),
      ),
    );
  }

  void _onOpened(RemoteMessage message) {
    sl<NotificationService>().openFromPayload(
      message.data['relatedEntityId']?.toString() ??
          message.data['notificationId']?.toString(),
    );
  }

  Future<void> dispose() async {
    await _tokenSub?.cancel();
    await _foregroundSub?.cancel();
    await _openedSub?.cancel();
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    debugPrint('FCM background ${message.messageId}');
  }
}

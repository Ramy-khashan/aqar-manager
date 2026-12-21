import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

class NotificationApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<NotificationModel>>> list() {
    return logApi('notification.list', () async {
      final rows = await _client
          .from('notifications')
          .select()
          .order('created_at', ascending: false)
          .limit(100);
      return Right(
        (rows as List)
            .map(
              (e) => NotificationModel.fromMap(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
      );
    });
  }

  static Future<void> markAllRead() async {
    printState('API ▶ notification.markAllRead');
    try {
      await _client.rpc('mark_notifications_read');
      printState('API ◀ notification.markAllRead OK');
    } catch (e, st) {
      printState('API ✖ notification.markAllRead $e');
      printState(st);
    }
  }

  static Future<void> markRead(String id) async {
    printState('API ▶ notification.markRead $id');
    try {
      await _client.from('notifications').update({'is_read': true}).eq('id', id);
      printState('API ◀ notification.markRead OK');
    } catch (e, st) {
      printState('API ✖ notification.markRead $e');
      printState(st);
    }
  }

  static Future<int> unreadCount() async {
    printState('API ▶ notification.unreadCount');
    try {
      final data = await _client.rpc('unread_notifications_count');
      final count = (data as num?)?.toInt() ?? 0;
      printState('API ◀ notification.unreadCount $count');
      return count;
    } catch (e, st) {
      printState('API ✖ notification.unreadCount $e');
      printState(st);
      return 0;
    }
  }

  static Future<void> checkDeadlines() async {
    printState('API ▶ notification.checkDeadlines');
    try {
      await _client.rpc('check_deadlines');
      printState('API ◀ notification.checkDeadlines OK');
    } catch (e, st) {
      printState('API ✖ notification.checkDeadlines $e');
      printState(st);
    }
  }
}

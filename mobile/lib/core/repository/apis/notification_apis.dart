import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/service_locator.dart';

class NotificationApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<NotificationModel>>> list() async {
    try {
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
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<void> markAllRead() async {
    await _client.rpc('mark_notifications_read');
  }

  static Future<int> unreadCount() async {
    final data = await _client.rpc('unread_notifications_count');
    return (data as num?)?.toInt() ?? 0;
  }

  static Future<void> checkDeadlines() async {
    try {
      await _client.rpc('check_deadlines');
    } catch (_) {}
  }
}

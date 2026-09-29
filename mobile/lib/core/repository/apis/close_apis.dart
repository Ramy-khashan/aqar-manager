import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

/// Closing and reopening a property, a stage, or a task.
///
/// The server writes one row. Everything nested under a closed item becomes
/// locked because the lock helpers walk upward, so reopening restores the
/// previous state of each child exactly.
class CloseApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static const property = 'property';
  static const stage = 'stage';
  static const task = 'task';

  static Future<Either<String, Unit>> close({
    required String kind,
    required String id,
  }) {
    return logApi('close.close', params: {'kind': kind, 'id': id}, () async {
      await _client.rpc('close_item', params: {'p_kind': kind, 'p_id': id});
      return const Right(unit);
    });
  }

  /// Owners and managers only.
  static Future<Either<String, Unit>> reopen({
    required String kind,
    required String id,
  }) {
    return logApi('close.reopen', params: {'kind': kind, 'id': id}, () async {
      await _client.rpc('reopen_item', params: {'p_kind': kind, 'p_id': id});
      return const Right(unit);
    });
  }

  static Future<void> set({
    required String kind,
    required String id,
    required bool closed,
  }) async {
    final result = closed
        ? await close(kind: kind, id: id)
        : await reopen(kind: kind, id: id);
    result.fold((l) => throw Exception(l), (_) {});
  }
}
